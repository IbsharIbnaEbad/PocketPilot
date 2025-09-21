import 'package:flutter/material.dart';
import 'package:pocketpilot/core/model/transaction.dart';
import 'package:pocketpilot/core/utils/constants.dart';
import 'package:pocketpilot/features/auth/provider/auth_provider.dart';
import 'package:pocketpilot/features/expence/screens/add_expense_screen.dart';
import 'package:pocketpilot/features/trasaction/providers/transaction_provider.dart';
import 'package:provider/provider.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({Key? key}) : super(key: key);

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  late TransactionsProvider provider;
  late String userId;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize provider and userId once
    provider = Provider.of<TransactionsProvider>(context, listen: false);
    userId = Provider.of<AuthProvider>(context, listen: false).user!.id;

    // Load transactions only once
    if (_isLoading) {
      provider.loadTransactions(userId).then((_) {
        setState(() {
          _isLoading = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Now listen for changes in provider filteredTransactions etc.
    provider = Provider.of<TransactionsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearch(context, provider),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['all', 'expense', 'income'].map((type) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FilterChip(
                    label: Text(type.toUpperCase()),
                    selected: provider.filterType == type,
                    onSelected: (_) {
                      provider.filter(type);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: provider.filteredTransactions.isEmpty
                ? const Center(child: Text('No transactions found.'))
                : ListView.builder(
              itemCount: provider.filteredTransactions.length,
              itemBuilder: (context, index) {
                final tx = provider.filteredTransactions[index];
                return Dismissible(
                  key: Key(tx.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) async {
                    await provider.deleteTransaction(tx.id, tx.type, userId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Transaction deleted')),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: tx.type == 'income' ? successGreen : errorRed,
                        child: Icon(
                          tx.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(tx.description),
                      subtitle: Text('${tx.category} • ${tx.date.day}/${tx.date.month}/${tx.date.year}'),
                      trailing: Text(
                        '${tx.currency} ${tx.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: tx.type == 'income' ? successGreen : errorRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () => _editTransaction(context, tx),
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

  void _showSearch(BuildContext context, TransactionsProvider provider) {
    showSearch(
      context: context,
      delegate: TransactionSearchDelegate(provider),
    );
  }

  void _editTransaction(BuildContext context, Transaction tx) {
    // TODO: Pass tx to edit screen for updating
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddExpenseScreen()),
    );
  }
}

class TransactionSearchDelegate extends SearchDelegate {
  final TransactionsProvider provider;

  TransactionSearchDelegate(this.provider);

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(
      icon: const Icon(Icons.clear),
      onPressed: () => query = '',
    ),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) {
    provider.search(query);
    return Consumer<TransactionsProvider>(
      builder: (context, provider, _) {
        if (provider.filteredTransactions.isEmpty) {
          return const Center(child: Text('No transactions found.'));
        }
        return ListView.builder(
          itemCount: provider.filteredTransactions.length,
          itemBuilder: (context, index) {
            final tx = provider.filteredTransactions[index];
            return ListTile(
              title: Text(tx.description),
              subtitle: Text('${tx.category} • ${tx.date.day}/${tx.date.month}/${tx.date.year}'),
              trailing: Text('${tx.currency} ${tx.amount.toStringAsFixed(2)}'),
              onTap: () {
                close(context, null);
                // Optionally open edit screen here
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container();
  }
}
