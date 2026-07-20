import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;

  final String title;

  final String description;

  final String venue;

  final String date;

  final String time;

  final int slots;

  final int registered;

  final String officerId;

  final String officerName;

  final String imageUrl;

  final String status;

  final Timestamp? createdAt;

  EventModel({
    required this.id,

    required this.title,

    required this.description,

    required this.venue,

    required this.date,

    required this.time,

    required this.slots,

    required this.registered,

    required this.officerId,

    required this.officerName,

    required this.imageUrl,

    required this.status,

    this.createdAt,
  });

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return EventModel(
      id: doc.id,

      title: data["title"] ?? "",

      description: data["description"] ?? "",

      venue: data["venue"] ?? "",

      date: data["date"] ?? "",

      time: data["time"] ?? "",

      slots: data["slots"] is int
          ? data["slots"]
          : int.tryParse(data["slots"].toString()) ?? 0,

      registered: data["registered"] is int
          ? data["registered"]
          : int.tryParse(data["registered"].toString()) ?? 0,

      officerId: data["officerId"] ?? "",

      officerName: data["officerName"] ?? "",

      imageUrl: data["imageUrl"] ?? "",

      status: data["status"] ?? "Active",

      createdAt: data["createdAt"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "title": title,

      "description": description,

      "venue": venue,

      "date": date,

      "time": time,

      "slots": slots,

      "registered": registered,

      "officerId": officerId,

      "officerName": officerName,

      "imageUrl": imageUrl,

      "status": status,

      "createdAt": createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  EventModel copyWith({
    String? title,

    String? description,

    String? venue,

    String? date,

    String? time,

    int? slots,

    int? registered,

    String? officerId,

    String? officerName,

    String? imageUrl,

    String? status,

    Timestamp? createdAt,
  }) {
    return EventModel(
      id: id,

      title: title ?? this.title,

      description: description ?? this.description,

      venue: venue ?? this.venue,

      date: date ?? this.date,

      time: time ?? this.time,

      slots: slots ?? this.slots,

      registered: registered ?? this.registered,

      officerId: officerId ?? this.officerId,

      officerName: officerName ?? this.officerName,

      imageUrl: imageUrl ?? this.imageUrl,

      status: status ?? this.status,

      createdAt: createdAt ?? this.createdAt,
    );
  }
}
