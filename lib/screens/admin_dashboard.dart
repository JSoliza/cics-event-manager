import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'user_management.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final FirestoreService firestore = FirestoreService.instance;

  Future<void> logout() async {
    await AuthService().logout();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil("/login", (route) => false);
  }

  void showLogoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            "Logout",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: const Text("Are you sure you want to logout?"),

          actionsPadding: const EdgeInsets.all(15),

          actions: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 45,

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,

                        foregroundColor: Colors.white,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),

                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },

                      child: const Text("Cancel"),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: SizedBox(
                    height: 45,

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,

                        foregroundColor: Colors.white,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),

                      onPressed: () async {
                        Navigator.pop(dialogContext);

                        await logout();
                      },

                      child: const Text("Logout"),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),

            onPressed: showLogoutDialog,
          ),
        ],
      ),

      body: StreamBuilder(
        stream: firestore.getUsers(),

        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = userSnapshot.data!;

          final totalUsers = users.length;

          final students = users.where((u) => u.role == "Student").length;

          final officers = users.where((u) => u.role == "Officer").length;

          return StreamBuilder(
            stream: firestore.getEvents(),

            builder: (context, eventSnapshot) {
              if (!eventSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final events = eventSnapshot.data!;

              return Padding(
                padding: const EdgeInsets.all(20),

                child: ListView(
                  children: [
                    const Text(
                      "Welcome Admin",

                      style: TextStyle(
                        fontSize: 26,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 30),

                    dashboardCard(
                      icon: Icons.people,
                      title: "Total Users",
                      value: "$totalUsers Accounts",
                    ),

                    dashboardCard(
                      icon: Icons.school,
                      title: "Students",
                      value: "$students Students",
                    ),

                    dashboardCard(
                      icon: Icons.badge,
                      title: "Event Officers",
                      value: "$officers Officers",
                    ),

                    dashboardCard(
                      icon: Icons.event,
                      title: "Active Events",
                      value: "${events.length} Events",
                    ),

                    const SizedBox(height: 20),

                    Card(
                      elevation: 5,

                      child: ListTile(
                        leading: const Icon(Icons.manage_accounts, size: 35),

                        title: const Text(
                          "Manage Users",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),

                        subtitle: const Text(
                          "Create, edit and manage accounts",
                        ),

                        trailing: const Icon(Icons.arrow_forward_ios),

                        onTap: () {
                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) => const UserManagement(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget dashboardCard({
    required IconData icon,

    required String title,

    required String value,
  }) {
    return Card(
      elevation: 5,

      margin: const EdgeInsets.only(bottom: 15),

      child: ListTile(
        leading: Icon(icon, size: 40, color: Colors.blue),

        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),

        subtitle: Text(value),
      ),
    );
  }
}
