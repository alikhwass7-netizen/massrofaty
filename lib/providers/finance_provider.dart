import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../data/models/account_model.dart';
import '../data/models/budget_model.dart';
import '../data/models/category_model.dart';
import '../data/models/debt_model.dart';
import '../data/models/saving_goal_model.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/finance_repository.dart';
import '../core/constants/app_currencies.dart';

class FinanceProvider extends ChangeNotifier {
  final FinanceRepository _repo = FinanceRepository();
  static const String _currencyKey = 'selected_currency_code';

  bool _isLoading = true;
  String _currencyCode = 'SAR';

  List<AccountModel> _accounts = [];
  List<CategoryModel> _categories = [];
  List<TransactionModel> _transactions = [];
  List<BudgetModel> _budgets = [];
  List<DebtModel> _debts = [];
  List<SavingGoalModel> _savingGoals = [];

  bool get isLoading => _isLoading;
  String get currencyCode => _currencyCode;
  AppCurrency get currency => AppCurrencies.fromCode(_currencyCode);

  List<AccountModel> get accounts => _accounts;
  List<CategoryModel> get categories => _categories;
  List<CategoryModel> get expenseCategories => _categories.where((c) => c.type == 'expense').toList();
  List<CategoryModel> get incomeCategories => _categories.where((c) => c.type == 'income').toList();
  List<TransactionModel> get transactions => _transactions;
  List<BudgetModel> get budgets => _budgets;
  List<DebtModel> get debts => _debts;
  List<SavingGoalModel> get savingGoals => _savingGoals;

  FinanceProvider() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _currencyCode = prefs.getString(_currencyKey) ?? 'SAR';
    await refreshAll();
  }

  Future<void> refreshAll() async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      _accounts = await _repo.getAccounts();
      _categories = await _repo.getCategories();
      _transactions = await _repo.getTransactions();
      _budgets = await _repo.getBudgets(now.month, now.year);
      _debts = await _repo.getDebts();
      _savingGoals = await _repo.getSavingGoals();
    } catch (e) {
      debugPrint('Error loading data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setCurrency(String code) async {
    _currencyCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, code);
  }

  // ===================== FINANCIAL METRICS =====================

  double get totalBalance {
    return _accounts.fold(0.0, (sum, acc) => sum + acc.balance);
  }

  double get totalIncomeThisMonth {
    final now = DateTime.now();
    return _transactions
        .where((t) => t.type == 'income' && t.date.month == now.month && t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpenseThisMonth {
    final now = DateTime.now();
    return _transactions
        .where((t) => t.type == 'expense' && t.date.month == now.month && t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get netSavingsThisMonth => totalIncomeThisMonth - totalExpenseThisMonth;

  double getCategorySpentThisMonth(String categoryId) {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.type == 'expense' &&
            t.categoryId == categoryId &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Map<CategoryModel, double> get categoryExpensesThisMonth {
    final now = DateTime.now();
    final Map<CategoryModel, double> map = {};
    for (final cat in expenseCategories) {
      final spent = _transactions
          .where((t) =>
              t.type == 'expense' &&
              t.categoryId == cat.id &&
              t.date.month == now.month &&
              t.date.year == now.year)
          .fold(0.0, (sum, t) => sum + t.amount);
      if (spent > 0) {
        map[cat] = spent;
      }
    }
    return map;
  }

  List<Map<String, dynamic>> getLast7DaysSpending() {
    final List<Map<String, dynamic>> result = [];
    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final spent = _transactions
          .where((t) =>
              t.type == 'expense' &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (sum, t) => sum + t.amount);

      result.add({
        'day': day,
        'amount': spent,
      });
    }

    return result;
  }

  // ===================== TRANSACTIONS =====================

  Future<void> addTransaction({
    required String type,
    required double amount,
    required String categoryId,
    required String accountId,
    String? toAccountId,
    required DateTime date,
    String? note,
  }) async {
    final newTx = TransactionModel(
      id: const Uuid().v4(),
      type: type,
      amount: amount,
      categoryId: categoryId,
      accountId: accountId,
      toAccountId: toAccountId,
      date: date,
      note: note,
      createdAt: DateTime.now(),
    );

    await _repo.addTransaction(newTx);
    await refreshAll();
  }

  Future<void> updateTransaction(TransactionModel oldTx, TransactionModel newTx) async {
    await _repo.updateTransaction(oldTx, newTx);
    await refreshAll();
  }

  Future<void> deleteTransaction(TransactionModel tx) async {
    await _repo.deleteTransaction(tx);
    await refreshAll();
  }

  Future<void> transferFunds({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    final transferTx = TransactionModel(
      id: const Uuid().v4(),
      type: 'transfer',
      amount: amount,
      categoryId: 'cat_other_expense',
      accountId: fromAccountId,
      toAccountId: toAccountId,
      date: date,
      note: note ?? 'تحويل بين الحسابات',
      createdAt: DateTime.now(),
    );

    await _repo.addTransaction(transferTx);
    await refreshAll();
  }

  // ===================== ACCOUNTS =====================

  Future<void> addAccount({
    required String name,
    required String type,
    required double initialBalance,
    required String iconKey,
    required int colorValue,
  }) async {
    final account = AccountModel(
      id: const Uuid().v4(),
      name: name,
      type: type,
      balance: initialBalance,
      initialBalance: initialBalance,
      iconKey: iconKey,
      colorValue: colorValue,
    );
    await _repo.addAccount(account);
    await refreshAll();
  }

  Future<void> updateAccount(AccountModel account) async {
    await _repo.updateAccount(account);
    await refreshAll();
  }

  Future<void> deleteAccount(String accountId) async {
    await _repo.deleteAccount(accountId);
    await refreshAll();
  }

  // ===================== CATEGORIES =====================

  Future<void> addCategory({
    required String nameAr,
    required String nameEn,
    required String iconKey,
    required int colorValue,
    required String type,
  }) async {
    final cat = CategoryModel(
      id: const Uuid().v4(),
      nameAr: nameAr,
      nameEn: nameEn,
      iconKey: iconKey,
      colorValue: colorValue,
      type: type,
      isDefault: false,
    );
    await _repo.addCategory(cat);
    await refreshAll();
  }

  // ===================== BUDGETS =====================

  Future<void> setBudget({
    required String categoryId,
    required double amount,
    required int month,
    required int year,
  }) async {
    final budget = BudgetModel(
      id: const Uuid().v4(),
      categoryId: categoryId,
      amount: amount,
      month: month,
      year: year,
    );
    await _repo.setBudget(budget);
    await refreshAll();
  }

  Future<void> deleteBudget(String budgetId) async {
    await _repo.deleteBudget(budgetId);
    await refreshAll();
  }

  // ===================== DEBTS =====================

  Future<void> addDebt({
    required String personName,
    required String type,
    required double amount,
    DateTime? dueDate,
    String? note,
  }) async {
    final debt = DebtModel(
      id: const Uuid().v4(),
      personName: personName,
      type: type,
      amount: amount,
      paidAmount: 0.0,
      dueDate: dueDate,
      note: note,
      createdAt: DateTime.now(),
    );
    await _repo.addDebt(debt);
    await refreshAll();
  }

  Future<void> updateDebt(DebtModel debt) async {
    await _repo.updateDebt(debt);
    await refreshAll();
  }

  Future<void> payDebtPartialOrFull(DebtModel debt, double payAmount) async {
    final newPaid = (debt.paidAmount + payAmount).clamp(0.0, debt.amount);
    final updated = debt.copyWith(
      paidAmount: newPaid,
      status: newPaid >= debt.amount ? 'settled' : 'active',
    );
    await _repo.updateDebt(updated);
    await refreshAll();
  }

  Future<void> deleteDebt(String debtId) async {
    await _repo.deleteDebt(debtId);
    await refreshAll();
  }

  // ===================== SAVINGS GOALS =====================

  Future<void> addSavingGoal({
    required String title,
    required double targetAmount,
    DateTime? targetDate,
    required String iconKey,
    required int colorValue,
  }) async {
    final goal = SavingGoalModel(
      id: const Uuid().v4(),
      title: title,
      targetAmount: targetAmount,
      currentAmount: 0.0,
      targetDate: targetDate,
      iconKey: iconKey,
      colorValue: colorValue,
      createdAt: DateTime.now(),
    );
    await _repo.addSavingGoal(goal);
    await refreshAll();
  }

  Future<void> updateSavingGoal(SavingGoalModel goal) async {
    await _repo.updateSavingGoal(goal);
    await refreshAll();
  }

  Future<void> depositToGoal(SavingGoalModel goal, double depositAmount) async {
    final newAmount = (goal.currentAmount + depositAmount).clamp(0.0, goal.targetAmount);
    final updated = goal.copyWith(currentAmount: newAmount);
    await _repo.updateSavingGoal(updated);
    await refreshAll();
  }

  Future<void> deleteSavingGoal(String goalId) async {
    await _repo.deleteSavingGoal(goalId);
    await refreshAll();
  }

  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  AccountModel? getAccountById(String id) {
    try {
      return _accounts.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
