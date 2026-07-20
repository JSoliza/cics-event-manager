import 'package:flutter/material.dart';

class AppConstants {
  // APP NAME

  static const String appName = "CICS Event Manager";

  // Firestore Collections

  static const String usersCollection = "users";

  static const String eventsCollection = "events";

  static const String registrationsCollection = "registrations";

  // User Roles

  static const String adminRole = "Admin";

  static const String officerRole = "Officer";

  static const String studentRole = "Student";

  // Account Status

  static const String activeStatus = "Active";

  static const String disabledStatus = "Disabled";

  // Default Padding

  static const double defaultPadding = 20.0;

  // Border Radius

  static const double borderRadius = 12.0;

  // App Colors

  static const Color primaryColor = Color(0xff1565C0);

  static const Color secondaryColor = Color(0xff42A5F5);

  static const Color backgroundColor = Color(0xffF5F7FB);

  static const Color cardColor = Colors.white;
}
