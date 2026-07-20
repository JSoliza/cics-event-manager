import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class OfficerHome extends StatefulWidget {
  const OfficerHome({super.key});

  @override
  State<OfficerHome> createState() => _OfficerHomeState();
}

class _OfficerHomeState extends State<OfficerHome> {
  final FirestoreService firestore = FirestoreService.instance;

  final searchController = TextEditingController();

  String search = "";

  dynamic selectedEvent;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: firestore.getEvents(),

      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final events = snapshot.data!;

        final filteredEvents = events.where((event) {
          return event.title.toLowerCase().contains(search.toLowerCase());
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              TextField(
                controller: searchController,

                decoration: InputDecoration(
                  labelText: "Search Event",

                  prefixIcon: const Icon(Icons.search),

                  border: const OutlineInputBorder(),
                ),

                onChanged: (value) {
                  setState(() {
                    search = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 150,

                child: ListView.builder(
                  itemCount: filteredEvents.length,

                  itemBuilder: (context, index) {
                    final event = filteredEvents[index];

                    return Card(
                      child: ListTile(
                        title: Text(event.title),

                        subtitle: Text(event.date),

                        onTap: () {
                          setState(() {
                            selectedEvent = event;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              if (selectedEvent != null)
                Expanded(
                  child: Card(
                    elevation: 4,

                    child: Padding(
                      padding: const EdgeInsets.all(20),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            selectedEvent.title,

                            style: const TextStyle(
                              fontSize: 22,

                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 15),

                          Text("Venue: ${selectedEvent.venue}"),

                          Text("Date: ${selectedEvent.date}"),

                          Text("Time: ${selectedEvent.time}"),

                          const SizedBox(height: 10),

                          Text(
                            "Participants: ${selectedEvent.registered}/${selectedEvent.slots}",

                            style: const TextStyle(
                              fontSize: 18,

                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text("Status: ${selectedEvent.status}"),

                          const SizedBox(height: 20),

                          Text(selectedEvent.description),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    searchController.dispose();

    super.dispose();
  }
}
