import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pocketpilot/core/utils/constants.dart';
import 'package:pocketpilot/features/trasaction/providers/transaction_provider.dart';
import 'package:pocketpilot/features/auth/provider/auth_provider.dart'; // Added for userId
import 'package:provider/provider.dart';


class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionsProvider>(
      builder: (context, provider, _) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final String? userId = authProvider.user?.id;

        return Scaffold(
          appBar: AppBar(title: const Text('Dashboard')),
          body: RefreshIndicator(
            onRefresh: () async {
              if (userId != null) {
                await provider.refresh(context); // Pass context to refresh
              }
            },
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A90E2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text('Total Balance', style: TextStyle(color: Colors.white, fontSize: 16)),
                        Text('\$${provider.totalBalance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: provider.expenseCategories.map((cat) => PieChartSectionData(
                          value: cat['amount'],
                          color: _getCategoryColor(cat['name']),
                          title: '${cat['percent']?.toStringAsFixed(1)}%',
                        )).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: BarChart(BarChartData(
                      barGroups: provider.monthlyTrends.map((trend) => BarChartGroupData(
                        x: trend['month'],
                        barRods: [BarChartRodData(toY: trend['amount'])],
                      )).toList(),
                    )),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: provider.recentTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = provider.recentTransactions[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: Icon(_getTypeIcon(tx.type), color: tx.type == 'income' ? successGreen : errorRed),
                          title: Text(tx.description),
                          subtitle: Text('${tx.category} • ${tx.date.day}/${tx.date.month}'),
                          trailing: Text('\$${tx.amount.toStringAsFixed(2)}', style: TextStyle(color: tx.type == 'income' ? successGreen : errorRed, fontWeight: FontWeight.bold)),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddModal(context),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Color _getCategoryColor(String category) => Colors.blue; // Placeholder
  IconData _getTypeIcon(String type) => type == 'income' ? Icons.arrow_downward : Icons.arrow_upward;
  void _showAddModal(BuildContext context) {}
}