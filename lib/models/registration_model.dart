import 'package:cloud_firestore/cloud_firestore.dart';

class RegistrationModel {
  final String id;

  final String studentId;

  final String studentName;

  final String studentNumber;

  final String eventId;

  final String eventTitle;

  final String status;

  final bool attendance;

  final Timestamp? registeredAt;

  RegistrationModel({
    required this.id,

    required this.studentId,

    required this.studentName,

    required this.studentNumber,

    required this.eventId,

    required this.eventTitle,

    required this.status,

    required this.attendance,

    this.registeredAt,
  });

  factory RegistrationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return RegistrationModel(
      id: doc.id,

      studentId: data['studentId'] ?? "",

      studentName: data['studentName'] ?? "",

      studentNumber: data['studentNumber'] ?? "",

      eventId: data['eventId'] ?? "",

      eventTitle: data['eventTitle'] ?? "",

      status: data['status'] ?? "Registered",

      attendance: data['attendance'] ?? false,

      registeredAt: data['registeredAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "studentId": studentId,

      "studentName": studentName,

      "studentNumber": studentNumber,

      "eventId": eventId,

      "eventTitle": eventTitle,

      "status": status,

      "attendance": attendance,

      "registeredAt": registeredAt ?? FieldValue.serverTimestamp(),
    };
  }

  RegistrationModel copyWith({String? status, bool? attendance}) {
    return RegistrationModel(
      id: id,

      studentId: studentId,

      studentName: studentName,

      studentNumber: studentNumber,

      eventId: eventId,

      eventTitle: eventTitle,

      status: status ?? this.status,

      attendance: attendance ?? this.attendance,

      registeredAt: registeredAt,
    );
  }
}
