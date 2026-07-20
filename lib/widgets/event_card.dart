import 'package:flutter/material.dart';

import '../models/event_model.dart';

class EventCard extends StatelessWidget {
  final EventModel event;

  final VoidCallback? onTap;

  const EventCard({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),

        color: Colors.white,

        boxShadow: const [BoxShadow(blurRadius: 5, color: Colors.black12)],
      ),

      child: InkWell(
        borderRadius: BorderRadius.circular(12),

        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(15),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              if (event.imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),

                  child: Image.network(
                    event.imageUrl,

                    height: 150,

                    width: double.infinity,

                    fit: BoxFit.cover,
                  ),
                ),

              const SizedBox(height: 12),

              Text(
                event.title,

                style: const TextStyle(
                  fontSize: 20,

                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                event.description,

                maxLines: 2,

                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  const Icon(Icons.location_on, size: 18),

                  const SizedBox(width: 5),

                  Text(event.venue),
                ],
              ),

              const SizedBox(height: 5),

              Row(
                children: [
                  const Icon(Icons.calendar_month, size: 18),

                  const SizedBox(width: 5),

                  Text("${event.date} ${event.time}"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
