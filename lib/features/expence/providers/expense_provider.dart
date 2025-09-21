import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketpilot/core/model/transaction.dart';
import 'package:pocketpilot/core/service/hive_service.dart';
import 'package:pocketpilot/core/service/supabase_service.dart';
import 'package:pocketpilot/core/utils/constants.dart';


class ExpensesProvider with ChangeNotifier {
  List<Transaction> _expenses = [];
  List<String> _categories = [...defaultCategories];

  List<Transaction> get expenses => _expenses;
  List<String> get categories => _categories;

  Future<void> loadExpenses(String userId) async {
    _expenses = await SupabaseService.getTransactions(userId, type: 'expense');
    await HiveService.cacheTransactions(_expenses);
    notifyListeners();
  }

  Future<void> addExpense(Transaction expense, XFile? receiptImage) async {
    String? receiptUrl;
    if (receiptImage != null) {
      final bytes = await receiptImage.readAsBytes();
      receiptUrl = await SupabaseService.uploadReceipt(expense.id, bytes);
    }
    final expenseWithReceipt = expense.copyWith(receiptUrl: receiptUrl);
    await SupabaseService.addTransaction(expenseWithReceipt, 'expenses');
    await loadExpenses(expense.userId);
    // Budget check and notify
  }

  Future<void> updateExpense(String id, Transaction updated) async {
    await SupabaseService.updateTransaction(id, updated, 'expenses');
    await loadExpenses(updated.userId);
  }

  Future<void> deleteExpense(String id, String userId) async {
    await SupabaseService.deleteTransaction(id, 'expenses');
    await loadExpenses(userId);
  }

  void addCustomCategory(String category) {
    _categories.add(category);
    // Save to DB
    notifyListeners();
  }
}

