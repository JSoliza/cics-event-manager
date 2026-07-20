import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _auth = AuthService();

  @override
  void initState() {
    super.initState();

    checkUser();
  }

  Future<void> checkUser() async {
    await Future.delayed(const Duration(seconds: 2));

    final user = await _auth.getCurrentUserData();

    if (!mounted) return;

    if (user == null) {
      Navigator.pushReplacementNamed(context, "/login");
    } else {
      switch (user.role) {
        case "Admin":
          Navigator.pushReplacementNamed(context, "/admin");

          break;

        case "Officer":
          Navigator.pushReplacementNamed(context, "/officer");

          break;

        default:
          Navigator.pushReplacementNamed(context, "/student");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Image.asset("assets/images/cics_logo.png", height: 120),

            const SizedBox(height: 30),

            const Text(
              "CICS Event Manager",

              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
