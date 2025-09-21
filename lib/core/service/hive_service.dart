import 'package:hive_flutter/hive_flutter.dart';
import 'package:pocketpilot/core/model/transaction.dart';
import 'package:pocketpilot/core/service/supabase_service.dart';


// class HiveService {
//   static Box<Transaction>? _transactionBox;
//
//   static Future<void> init() async {
//     Hive.registerAdapter(TransactionAdapter());
//     _transactionBox = await Hive.openBox<Transaction>('transactions');
//   }
//
//   static Future<void> cacheTransactions(List<Transaction> transactions) async {
//     await _transactionBox?.clear();
//     for (var tx in transactions) {
//       await _transactionBox?.put(tx.id, tx);
//     }
//   }
//
//   static List<Transaction> getCachedTransactions({String? type}) {
//     return _transactionBox?.values.where((tx) => type == null || tx.type == type).toList() ?? [];
//   }
//
//   // Sync: On app start/online, fetch from Supabase, cache, resolve conflicts (last modified wins)
//   static Future<void> sync(String userId) async {
//     final remote = await SupabaseService.getTransactions(userId);
//     final local = getCachedTransactions();
//     // Merge logic: Add new remote, update changed, etc.
//     await cacheTransactions(remote);
//   }
// }

class HiveService {
  static late Box<Transaction> _transactionBox;

  static Future<void> init() async {
    Hive.registerAdapter(TransactionAdapter());
    _transactionBox = await Hive.openBox<Transaction>('transactions');
  }

  static Future<void> cacheTransactions(List<Transaction> transactions) async {
    await _transactionBox.clear();
    for (var tx in transactions) {
      await _transactionBox.put(tx.id, tx);
    }
  }

  static List<Transaction> getCachedTransactions({String? type}) {
    return _transactionBox.values.where((tx) => type == null || tx.type == type).toList();
  }

  static Future<void> sync(String userId) async {
    final remoteExpenses = await SupabaseService.getTransactions(userId, type: 'expense');
    final remoteIncomes = await SupabaseService.getTransactions(userId, type: 'income');
    final remote = [...remoteExpenses, ...remoteIncomes];
    // Simple merge: replace local with remote
    await cacheTransactions(remote);
  }

  static Future<void> clear() async {}
}