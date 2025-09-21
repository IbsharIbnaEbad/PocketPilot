import 'package:flutter/material.dart';
import 'package:pocketpilot/core/model/user.dart';
import 'package:pocketpilot/core/service/hive_service.dart';
import 'package:pocketpilot/core/service/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// class AuthProvider with ChangeNotifier {
//   AppUser? _user;
//   bool _isLoading = false;
//
//   AppUser? get user => _user;
//   bool get isLoading => _isLoading;
//
//   /// Checks the current authenticated user from Supabase.
//   Future<void> checkCurrentUser() async {
//     try {
//       final currentUser = Supabase.instance.client.auth.currentUser;
//       if (currentUser != null) {
//         _user = AppUser(id: currentUser.id, email: currentUser.email ?? '');
//         await HiveService.sync(_user!.id);
//         notifyListeners();
//       }
//     } catch (e) {
//       print('Check current user error: $e');
//     }
//   }
//
//   /// Signs up a new user using email and password.
//   Future<void> signUp(String email, String password) async {
//     _isLoading = true;
//     notifyListeners();
//     try {
//       _user = await SupabaseService.signUp(email, password);
//       if (_user != null) {
//         await HiveService.sync(_user!.id);
//       }
//     } catch (e) {
//       print('Sign-up error: $e');
//       _user = null;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   /// Signs in an existing user using email and password.
//   Future<void> signIn(String email, String password) async {
//     _isLoading = true;
//     notifyListeners();
//     try {
//       _user = await SupabaseService.signIn(email, password);
//       if (_user != null) {
//         await HiveService.sync(_user!.id);
//       }
//     } catch (e) {
//       print('Sign-in error: $e');
//       _user = null;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   /// Signs out the current user.
//   Future<void> signOut() async {
//     _isLoading = true;
//     notifyListeners();
//     try {
//       await Supabase.instance.client.auth.signOut();
//       _user = null;
//       await HiveService.clear();
//     } catch (e) {
//       print('Sign-out error: $e');
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
// }


class AuthProvider with ChangeNotifier {
  AppUser? _user;
  bool _isLoading = false;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;

  Future<void> checkCurrentUser() async {
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser != null) {
        _user = AppUser(id: currentUser.id, email: currentUser.email ?? '');
        await HiveService.sync(_user!.id);
        notifyListeners();
      }
    } catch (e) {
      print('Check current user error: $e');
    }
  }

  Future<void> signUp(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await SupabaseService.signUp(email, password);
      if (_user != null) {
        await HiveService.sync(_user!.id);
      }
    } catch (e) {
      print('Sign-up error: $e');
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await SupabaseService.signIn(email, password);
      if (_user != null) {
        await HiveService.sync(_user!.id);
      }
    } catch (e) {
      print('Sign-in error: $e');
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    try {
      await Supabase.instance.client.auth.signOut();
      _user = null;
      await HiveService.clear();
    } catch (e) {
      print('Sign-out error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}