import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current Firebase Authentication user
  User? get currentUser => _auth.currentUser;

  // ==========================
  // LOGIN
  // ==========================

  Future<UserModel?> login(String email, String password) async {
    try {
      print("LOGIN 1: Firebase authentication");

      await _auth.signInWithEmailAndPassword(email: email, password: password);

      print("LOGIN 2: Searching Firestore user");

      QuerySnapshot snapshot = await _firestore
          .collection("users")
          .where("email", isEqualTo: email)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        throw "User record not found.";
      }

      UserModel user = UserModel.fromFirestore(snapshot.docs.first);

      print("LOGIN 3: User role ${user.role}");

      // Check account status

      if (user.status != "Active") {
        await logout();

        throw "Account is disabled.";
      }

      return user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case "user-not-found":
          throw "No account found.";

        case "wrong-password":
          throw "Incorrect password.";

        case "invalid-email":
          throw "Invalid email.";

        default:
          throw e.message ?? "Login failed.";
      }
    }
  }

  // ==========================
  // GET CURRENT USER DATA
  // USED BY SPLASH SCREEN
  // ==========================

  Future<UserModel?> getCurrentUserData() async {
    print("AUTH 1: Checking Firebase user");

    User? user = _auth.currentUser;

    print("AUTH 2: UID = ${user?.uid}");

    if (user == null) {
      print("AUTH 3: No logged in user");

      return null;
    }

    print("AUTH 4: Querying Firestore");

    QuerySnapshot snapshot = await _firestore
        .collection("users")
        .where("uid", isEqualTo: user.uid)
        .limit(1)
        .get();

    print("AUTH 5: Documents found ${snapshot.docs.length}");

    if (snapshot.docs.isEmpty) {
      print("AUTH 6: No user document");

      return null;
    }

    print("AUTH 7: Returning UserModel");

    return UserModel.fromFirestore(snapshot.docs.first);
  }

  // ==========================
  // GET USER ROLE
  // ==========================

  Future<String?> getUserRole() async {
    UserModel? user = await getCurrentUserData();

    return user?.role;
  }

  // ==========================
  // LOGOUT
  // ==========================

  Future<void> logout() async {
    await _auth.signOut();
  }

  // ==========================
  // PASSWORD RESET
  // ==========================

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ==========================
  // DELETE ACCOUNT
  // ==========================

  Future<void> deleteAccount() async {
    User? user = _auth.currentUser;

    if (user != null) {
      await user.delete();
    }
  }

  // ==========================
  // AUTH STATE LISTENER
  // ==========================

  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }
}
