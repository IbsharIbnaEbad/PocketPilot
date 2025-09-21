import 'dart:typed_data';

import 'package:pocketpilot/core/model/transaction.dart';
import 'package:pocketpilot/core/model/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';




// class SupabaseService {
//   static final SupabaseClient _supabase = Supabase.instance.client;
//
//   static Future<AppUser?> signUp(String email, String password) async {
//     try {
//       final response = await _supabase.auth.signUp(email: email, password: password);
//       if (response.session != null && response.user != null) {
//         return AppUser(id: response.user!.id, email: email);
//       }
//       return null;
//     } catch (e) {
//       print('Sign-up error: $e');
//       return null;
//     }
//   }
//
//   static Future<AppUser?> signIn(String email, String password) async {
//     try {
//       final response = await _supabase.auth.signInWithPassword(email: email, password: password);
//       if (response.session != null && response.user != null) {
//         return AppUser(id: response.user!.id, email: email);
//       }
//       return null;
//     } catch (e) {
//       print('Sign-in error: $e');
//       return null;
//     }
//   }
//
//   static Future<String?> uploadReceipt(String id, List<int> bytes) async {
//     try {
//       final uint8Bytes = Uint8List.fromList(bytes);
//       final response = await _supabase.storage.from('receipts').uploadBinary('$id.jpg', uint8Bytes);
//       if (response.isNotEmpty) {
//         return _supabase.storage.from('receipts').getPublicUrl('$id.jpg');
//       }
//       return null;
//     } catch (e) {
//       print('Upload receipt error: $e');
//       return null;
//     }
//   }
//
//   static Future<List<Transaction>> getTransactions(String userId, {String? type}) async {
//     try {
//       final table = type == 'expense' ? 'expenses' : 'incomes';
//       final data = await _supabase.from(table).select().eq('user_id', userId).order('date', ascending: false);
//       return data.map((map) => Transaction.fromMap(map)).toList();
//     } catch (e) {
//       print('Get transactions error: $e');
//       return [];
//     }
//   }
//
//   static Future<void> addTransaction(Transaction transaction, String table) async {
//     try {
//       await _supabase.from(table).insert(transaction.toMap());
//     } catch (e) {
//       print('Add transaction error: $e');
//     }
//   }
//
//   static Future<void> updateTransaction(String id, Transaction updated, String table) async {
//     try {
//       await _supabase.from(table).update(updated.toMap()).eq('id', id);
//     } catch (e) {
//       print('Update transaction error: $e');
//     }
//   }
//
//   static Future<void> deleteTransaction(String id, String table) async {
//     try {
//       await _supabase.from(table).delete().eq('id', id);
//     } catch (e) {
//       print('Delete transaction error: $e');
//     }
//   }
// }


class SupabaseService {
  static final _client = Supabase.instance.client;

  // Auth
  static Future<AppUser?> signUp(String email, String password) async {
    final res = await _client.auth.signUp(email: email, password: password);
    if (res.user != null) {
      return AppUser(id: res.user!.id, email: res.user!.email ?? '');
    }
    return null;
  }

  static Future<AppUser?> signIn(String email, String password) async {
    final res = await _client.auth.signInWithPassword(email: email, password: password);
    final user = res.data?.user;
    if (user != null) {
      return AppUser(id: user.id, email: user.email ?? '');
    }
    return null;
  }

  /// Sends a password reset email. Optionally pass redirectTo if you use deep links.
  static Future<bool> resetPasswordForEmail(String email, {String? redirectTo}) async {
    final res = await _client.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
    if (res != null && res.error == null) return true;
    return false;
  }

  // Transactions CRUD (table names: expenses, incomes)
  static Future<List<Transaction>> getTransactions(String userId, {String? type}) async {
    try {
      // If type is provided, query that table; else fetch both tables and merge
      final List<Transaction> result = [];
      if (type == null || type == 'expense') {
        final resp = await _client.from('expenses').select().eq('user_id', userId).execute();
        if (resp.error == null && resp.data != null) {
          for (var row in resp.data) {
            result.add(Transaction.fromMap(Map<String, dynamic>.from(row)));
          }
        }
      }
      if (type == null || type == 'income') {
        final resp = await _client.from('incomes').select().eq('user_id', userId).execute();
        if (resp.error == null && resp.data != null) {
          for (var row in resp.data) {
            result.add(Transaction.fromMap(Map<String, dynamic>.from(row)));
          }
        }
      }
      return result;
    } catch (e) {
      print('getTransactions error: $e');
      return [];
    }
  }

  static Future<bool> addTransaction(Transaction tx, String table) async {
    final res = await _client.from(table).insert(tx.toMap()).execute();
    return res.error == null;
  }

  static Future<bool> updateTransaction(String id, Transaction updated, String table) async {
    final res = await _client.from(table).update(updated.toMap()).eq('id', id).execute();
    return res.error == null;
  }

  static Future<bool> deleteTransaction(String id, String table) async {
    final res = await _client.from(table).delete().eq('id', id).execute();
    return res.error == null;
  }

  // Upload bytes to a storage bucket and return public URL
  static Future<String?> uploadReceipt(String path, Uint8List bytes, {String bucket = 'receipts'}) async {
    try {
      final filePath = 'receipts/$path'; // e.g. receipts/<uuid>.jpg
      // upload - use upload or uploadBinary depending on data type
      final res = await _client.storage.from(bucket).uploadBinary(filePath, bytes, fileOptions: FileOptions(upsert: true));
      if (res.error != null) {
        print('upload error: ${res.error!.message}');
        return null;
      }
      final publicRes = _client.storage.from(bucket).getPublicUrl(filePath);
      return publicRes.data;
    } catch (e) {
      print('uploadReceipt error: $e');
      return null;
    }
  }
}
