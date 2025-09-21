import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:csv/csv.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pocketpilot/core/model/transaction.dart';
import 'package:pocketpilot/core/utils/constants.dart';


class ReportsProvider with ChangeNotifier {
  Future<pw.Document> generatePdfReport(List<Transaction> transactions, DateTime start, DateTime end, String type) async {
    final pdf = pw.Document();
    final filtered = transactions.where((t) => t.date.isAfter(start.subtract(const Duration(days: 1))) && t.date.isBefore(end.add(const Duration(days: 1)))).toList();
    final grouped = filtered.groupBy((t) => t.category);

    pdf.addPage(
      pw.Page(
        build: (pw.Context ctx) => pw.Column(
          children: [
            pw.Text('Report: $type (${start.toLocal()} - ${end.toLocal()})', style: const pw.TextStyle(fontSize: 24)),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headers: ['Category', 'Total'],
              data: grouped.entries.map((e) => [e.key, e.value.fold(0.0, (sum, t) => sum + t.amount).toStringAsFixed(2)]).toList(),
            ),
          ],
        ),
      ),
    );
    return pdf;
  }

  Future<String> exportCsv(List<Transaction> transactions) async {
    List<List<dynamic>> csvData = [['ID', 'Type', 'Category', 'Amount', 'Date', 'Description']];
    csvData.addAll(transactions.map((t) => [t.id, t.type, t.category, t.amount, t.date.toIso8601String(), t.description]));
    final csv = const ListToCsvConverter().convert(csvData);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/report.csv');
    await file.writeAsString(csv);
    return file.path;
  }

  Future<String> exportPdf(pw.Document pdf) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/report.pdf');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }
}