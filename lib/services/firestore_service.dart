import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/event_model.dart';
import '../models/registration_model.dart';

class FirestoreService {
  static final FirestoreService instance = FirestoreService._internal();

  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // COLLECTIONS

  CollectionReference get _users => _firestore.collection("users");

  CollectionReference get _events => _firestore.collection("events");

  CollectionReference get _registrations =>
      _firestore.collection("registrations");

  // ============================
  // USER MANAGEMENT
  // ============================

  // Generate User ID

  Future<String> generateUserId() async {
    QuerySnapshot snapshot = await _users.get();

    int number = snapshot.docs.length + 1;

    return "User_${number.toString().padLeft(5, '0')}";
  }

  // Create User Firestore Document

  Future<void> createUser(UserModel user) async {
    String id = await generateUserId();

    await _users.doc(id).set(user.toMap());
  }

  // Get All Users

  Stream<List<UserModel>> getUsers() {
    return _users
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList(),
        );
  }

  // Get User By ID

  Future<UserModel?> getUserById(String id) async {
    DocumentSnapshot doc = await _users.doc(id).get();

    if (!doc.exists) {
      return null;
    }

    return UserModel.fromFirestore(doc);
  }

  // Update User

  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.id).update(user.toMap());
  }

  // Update User Status
  Future<void> updateUserStatus(String id, String status) async {
    await _users.doc(id).update({"status": status});
  }
  // Delete User

  Future<void> deleteUser(String id) async {
    await _users.doc(id).delete();
  }

  // Search User

  Future<List<UserModel>> searchUsers(String keyword) async {
    QuerySnapshot snapshot = await _users.get();

    return snapshot.docs
        .map((doc) => UserModel.fromFirestore(doc))
        .where(
          (user) =>
              user.fullname.toLowerCase().contains(keyword.toLowerCase()) ||
              user.email.toLowerCase().contains(keyword.toLowerCase()) ||
              user.studentNumber.contains(keyword),
        )
        .toList();
  }

  // ============================
  // EVENT MANAGEMENT
  // ============================

  // Generate Event ID

  Future<String> generateEventId() async {
    QuerySnapshot snapshot = await _events.get();

    int number = snapshot.docs.length + 1;

    return "Event_${number.toString().padLeft(5, '0')}";
  }

  // Create Event

  Future<void> createEvent(EventModel event) async {
    String id = await generateEventId();

    await _events.doc(id).set(event.toMap());
  }

  // Get Events

  Stream<List<EventModel>> getEvents() {
    return _events.snapshots().map((snapshot) {
      final events = snapshot.docs
          .map((doc) => EventModel.fromFirestore(doc))
          .where((event) => event.status == "Active")
          .toList();

      events.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });

      return events;
    });
  }

  // Update Event

  Future<void> updateEvent(EventModel event) async {
    await _events.doc(event.id).update(event.toMap());
  }

  // Delete Event

  Future<void> deleteEvent(String id) async {
    await _events.doc(id).delete();
  }

  // ============================
  // REGISTRATION MANAGEMENT
  // ============================

  // Generate Registration ID

  Future<String> generateRegistrationId() async {
    QuerySnapshot snapshot = await _registrations.get();

    int number = snapshot.docs.length + 1;

    return "Registration_${number.toString().padLeft(5, '0')}";
  }

  // Register Event
  Future<void> registerEvent(RegistrationModel registration) async {
    try {
      String id = await generateRegistrationId();

      debugPrint("========== REGISTER ==========");
      debugPrint("Document ID: $id");
      debugPrint(registration.toMap().toString());

      await _registrations.doc(id).set(registration.toMap());

      debugPrint("SUCCESS!");
    } catch (e) {
      debugPrint("REGISTER ERROR:");
      debugPrint(e.toString());

      rethrow;
    }
  }

  // CHECK IF STUDENT IS ALREADY REGISTERED
  Future<bool> isStudentRegistered(String studentId, String eventId) async {
    final snapshot = await _registrations
        .where("studentId", isEqualTo: studentId)
        .where("eventId", isEqualTo: eventId)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  // REGISTER STUDENT AND UPDATE EVENT COUNT
  Future<void> registerStudentToEvent(
    RegistrationModel registration,
    EventModel event,
  ) async {
    try {
      await registerEvent(registration);

      await _events.doc(event.id).update({
        "registered": FieldValue.increment(1),
      });

      debugPrint("EVENT COUNT UPDATED");
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Stream<List<RegistrationModel>> getStudentRegistrations(String studentId) {
    return _registrations
        .where("studentId", isEqualTo: studentId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => RegistrationModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Get Event Participants

  Stream<List<RegistrationModel>> getEventRegistrations(String eventId) {
    return _registrations
        .where("eventId", isEqualTo: eventId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => RegistrationModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Update Attendance

  Future<void> updateAttendance(String id, bool attendance) async {
    await _registrations.doc(id).update({"attendance": attendance});
  }

  // Cancel Registration

  Future<void> cancelRegistration(String id) async {
    await _registrations.doc(id).delete();
  }

  Future<void> unregisterEvent(String registrationId, String eventId) async {
    await _registrations.doc(registrationId).delete();

    await _events.doc(eventId).update({"registered": FieldValue.increment(-1)});
  }
}
