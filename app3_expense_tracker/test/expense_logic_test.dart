import 'package:flutter_test/flutter_test.dart';

import 'package:personal_expense_budget_tracker/models/transaction.dart';
import 'package:personal_expense_budget_tracker/utils/expense_logic.dart';

void main() {
  final transactions = [
    ExpenseTransaction(
      id: '1',
      title: 'Salary',
      amount: 50000,
      category: 'Other',
      date: DateTime(2026, 1, 1),
      isIncome: true,
    ),
    ExpenseTransaction(
      id: '2',
      title: 'Lunch',
      amount: 2500,
      category: 'Food',
      date: DateTime(2026, 1, 2),
      isIncome: false,
    ),
    ExpenseTransaction(
      id: '3',
      title: 'Transport',
      amount: 1500,
      category: 'Transport',
      date: DateTime(2026, 1, 3),
      isIncome: false,
    ),
  ];

  group('Expense Calculation Tests', () {
    test('Calculates total income correctly', () {
      expect(ExpenseLogic.calculateIncome(transactions), 50000);
    });

    test('Calculates total expenses correctly', () {
      expect(ExpenseLogic.calculateExpenses(transactions), 4000);
    });

    test('Calculates balance correctly', () {
      expect(ExpenseLogic.calculateBalance(transactions), 46000);
    });

    test('Filters transactions by category', () {
      final result = ExpenseLogic.filterTransactions(
        transactions,
        category: 'Food',
      );

      expect(result.length, 1);
      expect(result.first.title, 'Lunch');
    });

    test('Filters transactions by type', () {
      final result = ExpenseLogic.filterTransactions(
        transactions,
        type: 'Income',
      );

      expect(result.length, 1);
      expect(result.first.title, 'Salary');
    });

    test('Returns zero for an empty transaction list', () {
      expect(ExpenseLogic.calculateIncome([]), 0);
      expect(ExpenseLogic.calculateExpenses([]), 0);
      expect(ExpenseLogic.calculateBalance([]), 0);
    });
  });
}
