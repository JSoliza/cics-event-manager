import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  static final StorageService instance = StorageService._internal();

  StorageService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload Event Image

  Future<String> uploadEventImage(File image, String eventId) async {
    try {
      Reference ref = _storage.ref().child("event_images/$eventId.jpg");

      UploadTask uploadTask = ref.putFile(image);

      TaskSnapshot snapshot = await uploadTask;

      String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw e.toString();
    }
  }

  // Delete Event Image

  Future<void> deleteEventImage(String eventId) async {
    try {
      await _storage.ref().child("event_images/$eventId.jpg").delete();
    } catch (e) {
      // Ignore if image does not exist
    }
  }

  // Upload Profile Image

  Future<String> uploadProfileImage(File image, String userId) async {
    try {
      Reference ref = _storage.ref().child("profile_images/$userId.jpg");

      UploadTask uploadTask = ref.putFile(image);

      TaskSnapshot snapshot = await uploadTask;

      String url = await snapshot.ref.getDownloadURL();

      return url;
    } catch (e) {
      throw e.toString();
    }
  }

  // Delete Profile Image

  Future<void> deleteProfileImage(String userId) async {
    try {
      await _storage.ref().child("profile_images/$userId.jpg").delete();
    } catch (e) {}
  }
}
