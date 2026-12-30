
import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../utils/expense_logic.dart';
import '../services/transaction_storage.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<ExpenseTransaction> _transactions = [];

  final TransactionStorage _storage = TransactionStorage();

  bool _isLoading = true;

  String _selectedCategory = 'All';
  String _selectedType = 'All';

  final List<String> _categories = [
    'All',
    'Food',
    'Transport',
    'Data',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final savedTransactions =
      await _storage.loadTransactions();

      if (!mounted) return;

      setState(() {
        _transactions
          ..clear()
          ..addAll(savedTransactions);

        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not load saved transactions.',
          ),
        ),
      );
    }
  }

  Future<bool> _saveTransactions() async {
    try {
      await _storage.saveTransactions(
        List<ExpenseTransaction>.of(_transactions),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _openAddTransaction() async {
    final result = await Navigator.push<ExpenseTransaction>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      _transactions.insert(0, result);
    });

    final saved = await _saveTransactions();

    if (!mounted) return;

    if (!saved) {
      setState(() {
        _transactions.removeWhere(
              (item) => item.id == result.id,
        );
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Transaction added successfully'
              : 'Could not save transaction. Please try again.',
        ),
      ),
    );
  }

  Future<void> _deleteTransaction(
      ExpenseTransaction transaction,
      ) async {
    final index = _transactions.indexOf(transaction);

    if (index == -1) return;

    setState(() {
      _transactions.removeAt(index);
    });

    final saved = await _saveTransactions();

    if (!mounted) return;

    if (!saved) {
      setState(() {
        _transactions.insert(index, transaction);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save deletion. Please try again.',
          ),
        ),
      );

      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Transaction deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            _restoreTransaction(transaction, index);
          },
        ),
      ),
    );
  }

  Future<void> _restoreTransaction(
      ExpenseTransaction transaction,
      int index,
      ) async {
    if (_transactions.any(
          (item) => item.id == transaction.id,
    )) {
      return;
    }

    final restoreIndex = index > _transactions.length
        ? _transactions.length
        : index;

    setState(() {
      _transactions.insert(restoreIndex, transaction);
    });

    final saved = await _saveTransactions();

    if (!mounted) return;

    if (!saved) {
      setState(() {
        _transactions.removeWhere(
              (item) => item.id == transaction.id,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not restore transaction.',
          ),
        ),
      );
    }
  }

  String _formatMoney(double amount) {
    return '\u20A6${amount.toStringAsFixed(2)}';
  }

  Widget _summaryCard(
      String title,
      double amount,
      IconData icon,
      Color color,
      ) {
    return SizedBox(
      width: 160,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _formatMoney(amount),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final income =
    ExpenseLogic.calculateIncome(_transactions);

    final expenses =
    ExpenseLogic.calculateExpenses(_transactions);

    final balance =
    ExpenseLogic.calculateBalance(_transactions);

    final filteredTransactions =
    ExpenseLogic.filterTransactions(
      _transactions,
      category: _selectedCategory,
      type: _selectedType,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Expense & Budget Tracker',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _openAddTransaction,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
      ),

      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              12, 12, 12, 4,
            ),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                _summaryCard(
                  'Total Income',
                  income,
                  Icons.trending_up,
                  Colors.green,
                ),
                _summaryCard(
                  'Total Expenses',
                  expenses,
                  Icons.trending_down,
                  Colors.red,
                ),
                _summaryCard(
                  'Balance',
                  balance,
                  Icons.account_balance_wallet,
                  Colors.blue,
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(
              16, 12, 16, 6,
            ),
            child: Text(
              'Filter Transactions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategory = value;
                  });
                }
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            child: Wrap(
              spacing: 8,
              children: ['All', 'Income', 'Expense']
                  .map((type) {
                return ChoiceChip(
                  label: Text(type),
                  selected: _selectedType == type,
                  selectedColor: Colors.teal.shade100,
                  onSelected: (selected) {
                    setState(() {
                      _selectedType = type;
                    });
                  },
                );
              }).toList(),
            ),
          ),

          const Padding(
            padding: EdgeInsets.fromLTRB(
              16, 4, 16, 8,
            ),
            child: Text(
              'Recent Transactions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Expanded(
            child: filteredTransactions.isEmpty
                ? const Center(
              child: Text(
                'No transactions found.\n'
                    'Add a transaction to get started!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
                ),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.only(
                left: 12,
                right: 12,
                bottom: 90,
              ),
              itemCount:
              filteredTransactions.length,
              itemBuilder: (context, index) {
                final transaction =
                filteredTransactions[index];

                return Dismissible(
                  key: ValueKey(transaction.id),
                  direction:
                  DismissDirection.endToStart,
                  background: Container(
                    alignment:
                    Alignment.centerRight,
                    padding:
                    const EdgeInsets.only(
                      right: 20,
                    ),
                    margin:
                    const EdgeInsets.symmetric(
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (direction) {
                    _deleteTransaction(
                      transaction,
                    );
                  },
                  child: Card(
                    margin:
                    const EdgeInsets.symmetric(
                      vertical: 5,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                        transaction.isIncome
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        child: Icon(
                          transaction.isIncome
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color:
                          transaction.isIncome
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      title: Text(
                        transaction.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${transaction.category} \u2022 '
                            '${transaction.date.day}/'
                            '${transaction.date.month}/'
                            '${transaction.date.year}',
                      ),
                      trailing: Text(
                        '${transaction.isIncome ? '+' : '-'}'
                            '${_formatMoney(transaction.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color:
                          transaction.isIncome
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
