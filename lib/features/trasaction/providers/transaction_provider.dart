// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart'; // <-- Added for context.read<T>()
// import 'package:pocketpilot/core/model/transaction.dart';
// import 'package:pocketpilot/core/service/hive_service.dart';
// import 'package:pocketpilot/core/service/supabase_service.dart';
// import 'package:pocketpilot/features/auth/provider/auth_provider.dart';
//
// extension IterableExtensions<T> on Iterable<T> {
//   Map<K, List<T>> groupBy<K>(K Function(T) keyFunction) {
//     var map = <K, List<T>>{};
//     for (var element in this) {
//       final key = keyFunction(element);
//       map.putIfAbsent(key, () => []).add(element);
//     }
//     return map;
//   }
// }
//
// class TransactionsProvider with ChangeNotifier {
//   List<Transaction> _allTransactions = [];
//   List<Transaction> _filtered = [];
//   String _searchQuery = '';
//   String _filterType = 'all';
//
//   List<Transaction> get allTransactions => _allTransactions;
//   List<Transaction> get filteredTransactions => _filtered;
//   List<Transaction> get recentTransactions => _filtered.take(5).toList();
//
//   double get totalBalance {
//     final expenses = _allTransactions
//         .where((t) => t.type == 'expense')
//         .fold(0.0, (sum, t) => sum + t.amount);
//     final incomes = _allTransactions
//         .where((t) => t.type == 'income')
//         .fold(0.0, (sum, t) => sum + t.amount);
//     return incomes - expenses;
//   }
//
//   List<Map<String, dynamic>> get expenseCategories {
//     final expenses = _allTransactions.where((t) => t.type == 'expense');
//     final grouped = expenses.groupBy((t) => t.category);
//     final totalExpense = expenses.fold(0.0, (sum, t) => sum + t.amount);
//
//     return grouped.entries.map((e) {
//       final amount = e.value.fold(0.0, (sum, t) => sum + t.amount);
//       return {
//         'name': e.key,
//         'amount': amount,
//         'percent': totalExpense == 0 ? 0 : (amount / totalExpense) * 100
//       };
//     }).toList();
//   }
//
//   List<Map<String, dynamic>> get monthlyTrends {
//     final grouped = _allTransactions.groupBy((t) => '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}');
//
//     return grouped.entries.map((e) {
//       final amount = e.value.fold(0.0, (sum, t) => sum + (t.type == 'income' ? t.amount : -t.amount));
//       return {'month': e.key, 'amount': amount};
//     }).toList();
//   }
//
//   Future<void> loadTransactions(String userId) async {
//     final expenses = await SupabaseService.getTransactions(userId, type: 'expense');
//     final incomes = await SupabaseService.getTransactions(userId, type: 'income');
//     _allTransactions = [...expenses, ...incomes];
//     _applyFilters();
//     await HiveService.cacheTransactions(_allTransactions);
//     notifyListeners();
//   }
//
//   Future<void> refresh(BuildContext context) async {
//     final userId = context.read<AuthProvider>().user!.id;
//     await loadTransactions(userId);
//     await HiveService.sync(userId);
//   }
//
//   void search(String query) {
//     _searchQuery = query.toLowerCase();
//     _applyFilters();
//     notifyListeners();
//   }
//
//   void filter(String type) {
//     _filterType = type;
//     _applyFilters();
//     notifyListeners();
//   }
//
//   void _applyFilters() {
//     _filtered = _allTransactions.where((tx) {
//       final matchesType = _filterType == 'all' || tx.type == _filterType;
//       final matchesSearch = _searchQuery.isEmpty ||
//           tx.description.toLowerCase().contains(_searchQuery) ||
//           tx.category.toLowerCase().contains(_searchQuery);
//       return matchesType && matchesSearch;
//     }).toList();
//   }
//
//   Future<void> deleteTransaction(String id, String type, String userId) async {
//     final table = type == 'expense' ? 'expenses' : 'incomes';
//     await SupabaseService.deleteTransaction(id, table);
//     await loadTransactions(userId);
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- Added for context.read<T>()
import 'package:pocketpilot/core/model/transaction.dart';
import 'package:pocketpilot/core/service/hive_service.dart';
import 'package:pocketpilot/core/service/supabase_service.dart';
import 'package:pocketpilot/features/auth/provider/auth_provider.dart';

extension IterableExtensions<T> on Iterable<T> {
  Map<K, List<T>> groupBy<K>(K Function(T) keyFunction) {
    var map = <K, List<T>>{};
    for (var element in this) {
      final key = keyFunction(element);
      map.putIfAbsent(key, () => []).add(element);
    }
    return map;
  }
}

class TransactionsProvider with ChangeNotifier {
  List<Transaction> _allTransactions = [];
  List<Transaction> _filtered = [];
  String _searchQuery = '';
  String _filterType = 'all';

  List<Transaction> get allTransactions => _allTransactions;
  List<Transaction> get filteredTransactions => _filtered;
  List<Transaction> get recentTransactions => _filtered.take(5).toList();

  String get filterType => _filterType;  // <-- Added getter here

  double get totalBalance {
    final expenses = _allTransactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, t) => sum + t.amount);
    final incomes = _allTransactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, t) => sum + t.amount);
    return incomes - expenses;
  }

  List<Map<String, dynamic>> get expenseCategories {
    final expenses = _allTransactions.where((t) => t.type == 'expense');
    final grouped = expenses.groupBy((t) => t.category);
    final totalExpense = expenses.fold(0.0, (sum, t) => sum + t.amount);

    return grouped.entries.map((e) {
      final amount = e.value.fold(0.0, (sum, t) => sum + t.amount);
      return {
        'name': e.key,
        'amount': amount,
        'percent': totalExpense == 0 ? 0 : (amount / totalExpense) * 100
      };
    }).toList();
  }

  List<Map<String, dynamic>> get monthlyTrends {
    final grouped = _allTransactions.groupBy((t) => '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}');

    return grouped.entries.map((e) {
      final amount = e.value.fold(0.0, (sum, t) => sum + (t.type == 'income' ? t.amount : -t.amount));
      return {'month': e.key, 'amount': amount};
    }).toList();
  }

  Future<void> loadTransactions(String userId) async {
    final expenses = await SupabaseService.getTransactions(userId, type: 'expense');
    final incomes = await SupabaseService.getTransactions(userId, type: 'income');
    _allTransactions = [...expenses, ...incomes];
    _applyFilters();
    await HiveService.cacheTransactions(_allTransactions);
    notifyListeners();
  }

  Future<void> refresh(BuildContext context) async {
    final userId = context.read<AuthProvider>().user!.id;
    await loadTransactions(userId);
    await HiveService.sync(userId);
  }

  void search(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
    notifyListeners();
  }

  void filter(String type) {
    _filterType = type;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filtered = _allTransactions.where((tx) {
      final matchesType = _filterType == 'all' || tx.type == _filterType;
      final matchesSearch = _searchQuery.isEmpty ||
          tx.description.toLowerCase().contains(_searchQuery) ||
          tx.category.toLowerCase().contains(_searchQuery);
      return matchesType && matchesSearch;
    }).toList();
  }

  Future<void> deleteTransaction(String id, String type, String userId) async {
    final table = type == 'expense' ? 'expenses' : 'incomes';
    await SupabaseService.deleteTransaction(id, table);
    await loadTransactions(userId);
  }
}
