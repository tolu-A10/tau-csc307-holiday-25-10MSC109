import '../models/transaction.dart';

class ExpenseLogic {
  static double calculateIncome(
      List<ExpenseTransaction> transactions,
      ) {
    return transactions
        .where((item) => item.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  static double calculateExpenses(
      List<ExpenseTransaction> transactions,
      ) {
    return transactions
        .where((item) => !item.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  static double calculateBalance(
      List<ExpenseTransaction> transactions,
      ) {
    return calculateIncome(transactions) -
        calculateExpenses(transactions);
  }

  static List<ExpenseTransaction> filterTransactions(
      List<ExpenseTransaction> transactions, {
        String category = 'All',
        String type = 'All',
      }) {
    return transactions.where((item) {
      final matchesCategory =
          category == 'All' || item.category == category;

      final matchesType = type == 'All' ||
          (type == 'Income' && item.isIncome) ||
          (type == 'Expense' && !item.isIncome);

      return matchesCategory && matchesType;
    }).toList();
  }
}
