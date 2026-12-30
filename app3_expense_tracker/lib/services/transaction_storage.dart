
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/transaction.dart';

class TransactionStorage {
  static const String _storageKey = 'expense_transactions';

  final SharedPreferencesAsync _preferences;

  TransactionStorage({
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  Future<void> saveTransactions(
      List<ExpenseTransaction> transactions,
      ) async {
    final transactionData = transactions
        .map((transaction) => transaction.toJson())
        .toList();

    await _preferences.setString(
      _storageKey,
      jsonEncode(transactionData),
    );
  }

  Future<List<ExpenseTransaction>> loadTransactions() async {
    final savedData = await _preferences.getString(_storageKey);

    if (savedData == null || savedData.isEmpty) {
      return [];
    }

    final decodedData = jsonDecode(savedData);

    if (decodedData is! List) {
      throw const FormatException(
        'Saved transaction data is invalid.',
      );
    }

    return decodedData.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'Invalid transaction record.',
        );
      }

      return ExpenseTransaction.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }
}

