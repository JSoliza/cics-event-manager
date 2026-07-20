import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/firestore_service.dart';

class EditEvent extends StatefulWidget {
  final EventModel event;

  const EditEvent({super.key, required this.event});

  @override
  State<EditEvent> createState() => _EditEventState();
}

class _EditEventState extends State<EditEvent> {
  final FirestoreService firestore = FirestoreService.instance;

  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController venueController;
  late TextEditingController dateController;
  late TextEditingController timeController;
  late TextEditingController slotsController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.event.title);

    descriptionController = TextEditingController(
      text: widget.event.description,
    );

    venueController = TextEditingController(text: widget.event.venue);

    dateController = TextEditingController(text: widget.event.date);

    timeController = TextEditingController(text: widget.event.time);

    slotsController = TextEditingController(
      text: widget.event.slots.toString(),
    );
  }

  Future<void> saveEvent() async {
    if (titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        venueController.text.trim().isEmpty ||
        dateController.text.trim().isEmpty ||
        timeController.text.trim().isEmpty ||
        slotsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields.")),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    EventModel updated = EventModel(
      id: widget.event.id,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      venue: venueController.text.trim(),
      date: dateController.text.trim(),
      time: timeController.text.trim(),
      slots: int.parse(slotsController.text),
      registered: widget.event.registered,
      officerId: widget.event.officerId,
      officerName: widget.event.officerName,
      imageUrl: widget.event.imageUrl,
      status: widget.event.status,
    );

    await firestore.updateEvent(updated);

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Event updated successfully.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Event")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Title",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: venueController,
              decoration: const InputDecoration(
                labelText: "Venue",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: "Date",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: timeController,
              decoration: const InputDecoration(
                labelText: "Time",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: slotsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Slots",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveEvent,
                child: const Text(
                  "Save Changes",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    venueController.dispose();
    dateController.dispose();
    timeController.dispose();
    slotsController.dispose();
    super.dispose();
  }
}
