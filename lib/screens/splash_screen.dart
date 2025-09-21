import 'package:flutter/material.dart';
import 'package:pocketpilot/features/auth/screen/login_screen.dart';
import 'package:provider/provider.dart';
import '../features/auth/provider/auth_provider.dart';

import 'bottom_nav_screen.dart';
//
// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _checkAuth();
//   }
//
//   Future<void> _checkAuth() async {
//     await Future.delayed(const Duration(seconds: 2));  // Simulate load
//     final auth = context.read<AuthProvider>();
//     if (auth.user != null) {
//       await auth.refreshUser();  // Load data
//       if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => BottomNavScreen()));
//     } else {
//       if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Image.asset('assets/images/logo.png', height: 100),  // Add logo
//             const SizedBox(height: 20),
//             const CircularProgressIndicator(),
//             const SizedBox(height: 20),
//             const Text('FinTrack', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
//           ],
//         ),
//       ),
//     );
//   }
// }


class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    final auth = context.read<AuthProvider>();
    await auth.checkCurrentUser();
    if (auth.user != null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>  BottomNavScreen()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Image.asset('assets/images/logo.png', height: 100),
            SizedBox(height: 20),
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('FinTrack', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}