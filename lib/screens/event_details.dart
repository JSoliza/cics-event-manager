import 'package:flutter/material.dart';

import '../models/event_model.dart';
import '../models/registration_model.dart';
import '../models/user_model.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class EventDetails extends StatefulWidget {
  final EventModel event;

  const EventDetails({super.key, required this.event});

  @override
  State<EventDetails> createState() => _EventDetailsState();
}

class _EventDetailsState extends State<EventDetails> {
  final FirestoreService firestore = FirestoreService.instance;
  final AuthService auth = AuthService();

  bool loading = false;

  Future<void> registerEvent() async {
    final UserModel? user = await auth.getCurrentUserData();

    if (user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("User not found.")));
      return;
    }

    bool alreadyRegistered = await firestore.isStudentRegistered(
      user.id,
      widget.event.id,
    );

    if (alreadyRegistered) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You are already registered for this event."),
        ),
      );
      return;
    }

    if (!mounted) return;
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Register Event"),
        content: Text(
          "Are you sure you want to register for\n\n${widget.event.title}?",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text("Register"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      loading = true;
    });

    try {
      RegistrationModel registration = RegistrationModel(
        id: "",
        studentId: user.id,
        studentName: user.fullname,
        studentNumber: user.studentNumber,
        eventId: widget.event.id,
        eventTitle: widget.event.title,
        status: "Registered",
        attendance: false,
      );

      await firestore.registerStudentToEvent(registration, widget.event);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Registration Successful!"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text(e.toString())),
      );
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final int availableSlots = event.slots - event.registered;

    return Scaffold(
      appBar: AppBar(title: const Text("Event Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Text(event.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 25),
            infoRow(Icons.location_on, "Venue", event.venue),
            const SizedBox(height: 15),
            infoRow(Icons.calendar_month, "Date", event.date),
            const SizedBox(height: 15),
            infoRow(Icons.access_time, "Time", event.time),
            const SizedBox(height: 25),
            const Divider(),
            const SizedBox(height: 15),
            statRow("Total Capacity", "${event.slots}", Colors.black),
            const SizedBox(height: 10),
            statRow("Registered", "${event.registered}", Colors.blue),
            const SizedBox(height: 10),
            statRow(
              "Available Slots",
              "$availableSlots",
              availableSlots > 0 ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 35),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.app_registration),
                label: Text(
                  loading ? "Registering..." : "Register Event",
                  style: const TextStyle(fontSize: 18),
                ),
                onPressed: (loading || availableSlots <= 0)
                    ? null
                    : registerEvent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget statRow(String title, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
