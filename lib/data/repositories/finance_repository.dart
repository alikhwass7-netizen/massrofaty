import 'package:sqflite/sqflite.dart';
import '../../core/database/app_database.dart';
import '../models/account_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/debt_model.dart';
import '../models/saving_goal_model.dart';

class FinanceRepository {
  final AppDatabase _dbProvider = AppDatabase.instance;

  // ===================== ACCOUNTS =====================
  Future<List<AccountModel>> getAccounts() async {
    final db = await _dbProvider.database;
    final maps = await db.query('accounts', orderBy: 'is_default DESC, name ASC');
    return maps.map((m) => AccountModel.fromMap(m)).toList();
  }

  Future<void> addAccount(AccountModel account) async {
    final db = await _dbProvider.database;
    await db.insert('accounts', account.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateAccount(AccountModel account) async {
    final db = await _dbProvider.database;
    await db.update('accounts', account.toMap(), where: 'id = ?', whereArgs: [account.id]);
  }

  Future<void> deleteAccount(String accountId) async {
    final db = await _dbProvider.database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [accountId]);
    await db.delete('transactions', where: 'account_id = ? OR to_account_id = ?', whereArgs: [accountId, accountId]);
  }

  // ===================== CATEGORIES =====================
  Future<List<CategoryModel>> getCategories() async {
    final db = await _dbProvider.database;
    final maps = await db.query('categories', orderBy: 'name_ar ASC');
    return maps.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<void> addCategory(CategoryModel category) async {
    final db = await _dbProvider.database;
    await db.insert('categories', category.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateCategory(CategoryModel category) async {
    final db = await _dbProvider.database;
    await db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
  }

  Future<void> deleteCategory(String categoryId) async {
    final db = await _dbProvider.database;
    await db.delete('categories', where: 'id = ?', whereArgs: [categoryId]);
  }

  // ===================== TRANSACTIONS =====================
  Future<List<TransactionModel>> getTransactions() async {
    final db = await _dbProvider.database;
    final maps = await db.query('transactions', orderBy: 'date DESC, created_at DESC');
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      await txn.insert('transactions', transaction.toMap());

      // Adjust account balances
      if (transaction.type == 'expense') {
        await _adjustAccountBalance(txn, transaction.accountId, -transaction.amount);
      } else if (transaction.type == 'income') {
        await _adjustAccountBalance(txn, transaction.accountId, transaction.amount);
      } else if (transaction.type == 'transfer' && transaction.toAccountId != null) {
        await _adjustAccountBalance(txn, transaction.accountId, -transaction.amount);
        await _adjustAccountBalance(txn, transaction.toAccountId!, transaction.amount);
      }
    });
  }

  Future<void> updateTransaction(TransactionModel oldTx, TransactionModel newTx) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      // Revert old transaction balance impact
      if (oldTx.type == 'expense') {
        await _adjustAccountBalance(txn, oldTx.accountId, oldTx.amount);
      } else if (oldTx.type == 'income') {
        await _adjustAccountBalance(txn, oldTx.accountId, -oldTx.amount);
      } else if (oldTx.type == 'transfer' && oldTx.toAccountId != null) {
        await _adjustAccountBalance(txn, oldTx.accountId, oldTx.amount);
        await _adjustAccountBalance(txn, oldTx.toAccountId!, -oldTx.amount);
      }

      // Apply new transaction balance impact
      if (newTx.type == 'expense') {
        await _adjustAccountBalance(txn, newTx.accountId, -newTx.amount);
      } else if (newTx.type == 'income') {
        await _adjustAccountBalance(txn, newTx.accountId, newTx.amount);
      } else if (newTx.type == 'transfer' && newTx.toAccountId != null) {
        await _adjustAccountBalance(txn, newTx.accountId, -newTx.amount);
        await _adjustAccountBalance(txn, newTx.toAccountId!, newTx.amount);
      }

      await txn.update('transactions', newTx.toMap(), where: 'id = ?', whereArgs: [newTx.id]);
    });
  }

  Future<void> deleteTransaction(TransactionModel transaction) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      // Revert balance impact
      if (transaction.type == 'expense') {
        await _adjustAccountBalance(txn, transaction.accountId, transaction.amount);
      } else if (transaction.type == 'income') {
        await _adjustAccountBalance(txn, transaction.accountId, -transaction.amount);
      } else if (transaction.type == 'transfer' && transaction.toAccountId != null) {
        await _adjustAccountBalance(txn, transaction.accountId, transaction.amount);
        await _adjustAccountBalance(txn, transaction.toAccountId!, -transaction.amount);
      }

      await txn.delete('transactions', where: 'id = ?', whereArgs: [transaction.id]);
    });
  }

  Future<void> _adjustAccountBalance(DatabaseExecutor txn, String accountId, double delta) async {
    final res = await txn.query('accounts', columns: ['balance'], where: 'id = ?', whereArgs: [accountId]);
    if (res.isNotEmpty) {
      final currentBalance = (res.first['balance'] as num).toDouble();
      final newBalance = currentBalance + delta;
      await txn.update(
        'accounts',
        {'balance': newBalance},
        where: 'id = ?',
        whereArgs: [accountId],
      );
    }
  }

  // ===================== BUDGETS =====================
  Future<List<BudgetModel>> getBudgets(int month, int year) async {
    final db = await _dbProvider.database;
    final maps = await db.query(
      'budgets',
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    return maps.map((m) => BudgetModel.fromMap(m)).toList();
  }

  Future<void> setBudget(BudgetModel budget) async {
    final db = await _dbProvider.database;
    await db.insert('budgets', budget.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteBudget(String budgetId) async {
    final db = await _dbProvider.database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [budgetId]);
  }

  // ===================== DEBTS =====================
  Future<List<DebtModel>> getDebts() async {
    final db = await _dbProvider.database;
    final maps = await db.query('debts', orderBy: 'status ASC, created_at DESC');
    return maps.map((m) => DebtModel.fromMap(m)).toList();
  }

  Future<void> addDebt(DebtModel debt) async {
    final db = await _dbProvider.database;
    await db.insert('debts', debt.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateDebt(DebtModel debt) async {
    final db = await _dbProvider.database;
    await db.update('debts', debt.toMap(), where: 'id = ?', whereArgs: [debt.id]);
  }

  Future<void> deleteDebt(String debtId) async {
    final db = await _dbProvider.database;
    await db.delete('debts', where: 'id = ?', whereArgs: [debtId]);
  }

  // ===================== SAVINGS GOALS =====================
  Future<List<SavingGoalModel>> getSavingGoals() async {
    final db = await _dbProvider.database;
    final maps = await db.query('saving_goals', orderBy: 'created_at DESC');
    return maps.map((m) => SavingGoalModel.fromMap(m)).toList();
  }

  Future<void> addSavingGoal(SavingGoalModel goal) async {
    final db = await _dbProvider.database;
    await db.insert('saving_goals', goal.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateSavingGoal(SavingGoalModel goal) async {
    final db = await _dbProvider.database;
    await db.update('saving_goals', goal.toMap(), where: 'id = ?', whereArgs: [goal.id]);
  }

  Future<void> deleteSavingGoal(String goalId) async {
    final db = await _dbProvider.database;
    await db.delete('saving_goals', where: 'id = ?', whereArgs: [goalId]);
  }

  // Clear all data (for restore / reset)
  Future<void> clearAllData() async {
    final db = await _dbProvider.database;
    await db.delete('transactions');
    await db.delete('budgets');
    await db.delete('debts');
    await db.delete('saving_goals');
    await db.update('accounts', {'balance': 0.0});
  }
}

