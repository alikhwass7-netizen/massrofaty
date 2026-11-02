import 'package:flutter_test/flutter_test.dart';
import 'package:massroofaty/core/utils/currency_formatter.dart';
import 'package:massroofaty/data/models/debt_model.dart';
import 'package:massroofaty/data/models/saving_goal_model.dart';
import 'package:massroofaty/data/models/account_model.dart';
import 'package:massroofaty/data/models/transaction_model.dart';

void main() {
  group('Currency Formatter Tests', () {
    test('Formats standard amount correctly', () {
      final formatted = CurrencyFormatter.format(1500.50, currencyCode: 'SAR');
      expect(formatted, contains('1,500.50'));
      expect(formatted, contains('ر.س'));
    });

    test('Formats compact amount correctly', () {
      final formatted = CurrencyFormatter.formatCompact(1000000, currencyCode: 'EGP');
      expect(formatted, contains('1M'));
      expect(formatted, contains('ج.م'));
    });
  });

  group('Debt Model Calculations', () {
    test('Calculates remaining amount and progress accurately', () {
      final debt = DebtModel(
        id: '1',
        personName: 'أحمد',
        type: 'owes_me',
        amount: 1000.0,
        paidAmount: 250.0,
        createdAt: DateTime.now(),
      );

      expect(debt.remainingAmount, 750.0);
      expect(debt.progress, 0.25);
      expect(debt.isSettled, false);

      final settledDebt = debt.copyWith(paidAmount: 1000.0);
      expect(settledDebt.remainingAmount, 0.0);
      expect(settledDebt.progress, 1.0);
      expect(settledDebt.isSettled, true);
    });
  });

  group('Savings Goal Model Calculations', () {
    test('Calculates progress and completion status', () {
      final goal = SavingGoalModel(
        id: '1',
        title: 'شراء حاسوب',
        targetAmount: 5000.0,
        currentAmount: 2500.0,
        iconKey: 'electronics',
        colorValue: 0xFF10B981,
        createdAt: DateTime.now(),
      );

      expect(goal.remainingAmount, 2500.0);
      expect(goal.progress, 0.5);
      expect(goal.isCompleted, false);

      final completedGoal = goal.copyWith(currentAmount: 5000.0);
      expect(completedGoal.remainingAmount, 0.0);
      expect(completedGoal.isCompleted, true);
    });
  });

  group('Account & Transaction Model Mapping', () {
    test('AccountModel toMap and fromMap works correctly', () {
      const account = AccountModel(
        id: 'acc_test',
        name: 'بنك الرياض',
        type: 'bank',
        balance: 3500.0,
        initialBalance: 1000.0,
        iconKey: 'bank',
        colorValue: 0xFF0284C7,
        isDefault: true,
      );

      final map = account.toMap();
      final fromMap = AccountModel.fromMap(map);

      expect(fromMap.id, account.id);
      expect(fromMap.name, account.name);
      expect(fromMap.balance, account.balance);
      expect(fromMap.isDefault, true);
    });

    test('TransactionModel toMap and fromMap works correctly', () {
      final tx = TransactionModel(
        id: 'tx_test',
        type: 'expense',
        amount: 120.0,
        categoryId: 'cat_food',
        accountId: 'acc_cash',
        date: DateTime(2026, 11, 2),
        note: 'غداء عمل',
        createdAt: DateTime(2026, 11, 2, 14, 0),
      );

      final map = tx.toMap();
      final fromMap = TransactionModel.fromMap(map);

      expect(fromMap.id, tx.id);
      expect(fromMap.amount, 120.0);
      expect(fromMap.type, 'expense');
      expect(fromMap.note, 'غداء عمل');
    });
  });
}

