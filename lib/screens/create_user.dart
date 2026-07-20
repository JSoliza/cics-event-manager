import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firestore_service.dart';
import '../models/user_model.dart';

class CreateUser extends StatefulWidget {
  const CreateUser({super.key});

  @override
  State<CreateUser> createState() => _CreateUserState();
}

class _CreateUserState extends State<CreateUser> {
  final FirestoreService firestore = FirestoreService.instance;

  final FirebaseAuth auth = FirebaseAuth.instance;

  final fullnameController = TextEditingController();

  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  final studentNumberController = TextEditingController();

  final courseController = TextEditingController();

  final yearController = TextEditingController();

  String role = "Student";

  bool loading = false;

  Future<void> createAccount() async {
    if (fullnameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty ||
        studentNumberController.text.trim().isEmpty ||
        courseController.text.trim().isEmpty ||
        yearController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
      );

      return;
    }

    try {
      setState(() {
        loading = true;
      });

      UserCredential result = await auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),

        password: passwordController.text.trim(),
      );

      String uid = result.user!.uid;

      UserModel user = UserModel(
        id: "",

        uid: uid,

        fullname: fullnameController.text.trim(),

        email: emailController.text.trim(),

        studentNumber: studentNumberController.text.trim(),

        course: courseController.text.trim(),

        year: yearController.text.trim(),

        role: role,

        status: "Active",
      );

      await firestore.createUser(user);

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account Created Successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [
            TextField(
              controller: fullnameController,

              decoration: const InputDecoration(
                labelText: "Full Name",

                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: emailController,

              decoration: const InputDecoration(
                labelText: "Email",

                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: passwordController,

              obscureText: true,

              decoration: const InputDecoration(
                labelText: "Password",

                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: studentNumberController,

              decoration: const InputDecoration(
                labelText: "Student Number",

                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: courseController,

              decoration: const InputDecoration(
                labelText: "Course",

                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: yearController,

              decoration: const InputDecoration(
                labelText: "Year",

                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField(
              value: role,

              decoration: const InputDecoration(
                labelText: "Role",

                border: OutlineInputBorder(),
              ),

              items: [
                "Student",

                "Officer",

                "Admin",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),

              onChanged: (value) {
                setState(() {
                  role = value.toString();
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 50,

              child: ElevatedButton(
                onPressed: loading ? null : createAccount,

                child: loading
                    ? const CircularProgressIndicator()
                    : const Text(
                        "Create Account",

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
    fullnameController.dispose();

    emailController.dispose();

    passwordController.dispose();

    studentNumberController.dispose();

    courseController.dispose();

    yearController.dispose();

    super.dispose();
  }
}
