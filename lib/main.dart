import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/officer_dashboard.dart';
import 'firebase_options.dart';

import 'utils/app_theme.dart';

import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';

import 'screens/student_home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const CICSApp());
}

class CICSApp extends StatelessWidget {
  const CICSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: "CICS Event Manager",

      theme: AppTheme.lightTheme,

      initialRoute: "/splash",

      routes: {
        "/splash": (context) => const SplashScreen(),

        "/login": (context) => const LoginScreen(),

        "/admin": (context) => const AdminHomeScreen(),

        "/officer": (context) => const OfficerDashboard(),

        "/student": (context) => const StudentHome(),
      },
    );
  }
}
