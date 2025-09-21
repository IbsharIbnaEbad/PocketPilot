import 'package:flutter/material.dart';
import 'package:pocketpilot/features/trasaction/providers/transaction_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import '../providers/reports_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final transactionsProvider = Provider.of<TransactionsProvider>(context);
    final reportsProvider = Provider.of<ReportsProvider>(context);
    // Assume tabs for Summary, Trends, Insights
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Column(
        children: [
          // Date range picker (implement with showDateRangePicker)
          ElevatedButton(
            onPressed: () async {
              final range = await showDateRangePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime.now());
              if (range != null) {
                final pdf = await reportsProvider.generatePdfReport(transactionsProvider.allTransactions, range.start, range.end, 'Monthly');
                final pdfPath = await reportsProvider.exportPdf(pdf);
                Share.shareXFiles([XFile(pdfPath)], text: 'Your report');
              }
            },
            child: const Text('Generate and Share PDF Report'),
          ),
          // Add CSV export similar
          // Charts and tables using fl_chart
        ],
      ),
    );
  }
}