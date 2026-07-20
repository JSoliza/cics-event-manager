import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String uid;

  final String fullname;
  final String email;

  final String studentNumber;

  final String course;
  final String year;

  final String role;

  final String status;

  final Timestamp? createdAt;

  UserModel({
    required this.id,

    required this.uid,

    required this.fullname,

    required this.email,

    required this.studentNumber,

    required this.course,

    required this.year,

    required this.role,

    required this.status,

    this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return UserModel(
      id: doc.id,
      uid: data["uid"]?.toString() ?? "",
      fullname: data["fullname"]?.toString() ?? "",
      email: data["email"]?.toString() ?? "",
      studentNumber: data["studentNumber"]?.toString() ?? "",
      course: data["course"]?.toString() ?? "",
      year: data["year"]?.toString() ?? "",
      role: data["role"]?.toString() ?? "Student",
      status: data["status"]?.toString() ?? "Active",
      createdAt: data["createdAt"] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,

      "fullname": fullname,

      "email": email,

      "studentNumber": studentNumber,

      "course": course,

      "year": year,

      "role": role,

      "status": status,

      "createdAt": createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  UserModel copyWith({
    String? fullname,

    String? email,

    String? studentNumber,

    String? course,

    String? year,

    String? role,

    String? status,
  }) {
    return UserModel(
      id: id,

      uid: uid,

      fullname: fullname ?? this.fullname,

      email: email ?? this.email,

      studentNumber: studentNumber ?? this.studentNumber,

      course: course ?? this.course,

      year: year ?? this.year,

      role: role ?? this.role,

      status: status ?? this.status,

      createdAt: createdAt,
    );
  }
}
