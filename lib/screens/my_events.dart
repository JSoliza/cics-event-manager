import 'package:flutter/material.dart';

import '../models/registration_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class MyEvents extends StatefulWidget {
  const MyEvents({super.key});

  @override
  State<MyEvents> createState() => _MyEventsState();
}

class _MyEventsState extends State<MyEvents> {
  final FirestoreService firestore = FirestoreService.instance;
  final AuthService auth = AuthService();

  String studentId = "";
  bool loadingUser = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final user = await auth.getCurrentUserData();

    if (user != null) {
      debugPrint("==========");
      debugPrint("Firestore User Document ID : ${user.id}");
      debugPrint("Firebase UID              : ${user.uid}");
      debugPrint("Student Number            : ${user.studentNumber}");
      debugPrint("==========");

      setState(() {
        studentId = user.id;
        loadingUser = false;
      });
    } else {
      setState(() {
        loadingUser = false;
      });
    }
  }

  Future<void> unregister(RegistrationModel registration) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Unregister"),
        content: Text(
          "Do you want to unregister from\n\n${registration.eventTitle}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Unregister"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await firestore.unregisterEvent(registration.id, registration.eventId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Event unregistered successfully."),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loadingUser) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (studentId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Unable to load student account.",
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("My Events")),
      body: StreamBuilder<List<RegistrationModel>>(
        stream: firestore.getStudentRegistrations(studentId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final registrations = snapshot.data ?? [];

          if (registrations.isEmpty) {
            return const Center(
              child: Text(
                "No registered events.",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: registrations.length,
            itemBuilder: (context, index) {
              final registration = registrations[index];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.event_available, color: Colors.white),
                  ),
                  title: Text(
                    registration.eventTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Status: ${registration.status}"),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () => unregister(registration),
                    child: const Text("Unregister"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
