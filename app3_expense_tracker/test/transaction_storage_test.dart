import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:personal_expense_budget_tracker/models/transaction.dart';
import 'package:personal_expense_budget_tracker/services/transaction_storage.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() {
    SharedPreferencesAsyncPlatform.instance = null;
  });

  group('Transaction Storage Tests', () {
    test('Saves and loads transactions successfully', () async {
      final storage = TransactionStorage();

      final transactions = [
        ExpenseTransaction(
          id: '1',
          title: 'Lunch',
          amount: 500,
          category: 'Food',
          date: DateTime(2026, 12, 30),
          isIncome: false,
        ),
      ];

      await storage.saveTransactions(transactions);

      // Create another storage instance to simulate reopening.
      final newStorage = TransactionStorage();

      final restored = await newStorage.loadTransactions();

      expect(restored.length, 1);
      expect(restored.first.id, '1');
      expect(restored.first.title, 'Lunch');
      expect(restored.first.amount, 500);
      expect(restored.first.category, 'Food');
      expect(restored.first.isIncome, false);
    });

    test('Returns an empty list when no transactions exist',
            () async {
          final storage = TransactionStorage();

          final result = await storage.loadTransactions();

          expect(result, isEmpty);
        });

    test('Updates previously saved transactions', () async {
      final storage = TransactionStorage();

      final firstTransaction = ExpenseTransaction(
        id: '1',
        title: 'Lunch',
        amount: 500,
        category: 'Food',
        date: DateTime(2026, 12, 30),
        isIncome: false,
      );

      await storage.saveTransactions([firstTransaction]);

      final updatedTransactions = [
        firstTransaction,
        ExpenseTransaction(
          id: '2',
          title: 'Salary',
          amount: 50000,
          category: 'Other',
          date: DateTime(2026, 12, 30),
          isIncome: true,
        ),
      ];

      await storage.saveTransactions(updatedTransactions);

      final restored = await storage.loadTransactions();

      expect(restored.length, 2);
      expect(restored.last.title, 'Salary');
    });
  });
}
