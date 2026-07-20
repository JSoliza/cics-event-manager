import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/firestore_service.dart';

class EditUser extends StatefulWidget {
  final UserModel user;

  const EditUser({super.key, required this.user});

  @override
  State<EditUser> createState() => _EditUserState();
}

class _EditUserState extends State<EditUser> {
  final FirestoreService firestore = FirestoreService.instance;

  late TextEditingController fullnameController;
  late TextEditingController emailController;
  late TextEditingController studentNumberController;
  late TextEditingController courseController;
  late TextEditingController yearController;

  String selectedRole = "Student";
  String selectedStatus = "Active";

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    fullnameController = TextEditingController(text: widget.user.fullname);

    emailController = TextEditingController(text: widget.user.email);

    studentNumberController = TextEditingController(
      text: widget.user.studentNumber,
    );

    courseController = TextEditingController(text: widget.user.course);

    yearController = TextEditingController(text: widget.user.year);

    selectedRole = widget.user.role;
    selectedStatus = widget.user.status;
  }

  Future<void> saveChanges() async {
    if (fullnameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        studentNumberController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete required fields")),
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    UserModel updatedUser = UserModel(
      id: widget.user.id,

      uid: widget.user.uid,

      fullname: fullnameController.text.trim(),

      email: emailController.text.trim(),

      studentNumber: studentNumberController.text.trim(),

      course: courseController.text.trim(),

      year: yearController.text.trim(),

      role: selectedRole,

      status: selectedStatus,

      createdAt: widget.user.createdAt,
    );

    await firestore.updateUser(updatedUser);

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("User Updated Successfully")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit User")),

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

            const SizedBox(height: 20),

            DropdownButtonFormField(
              value: selectedRole,

              decoration: const InputDecoration(
                labelText: "Role",
                border: OutlineInputBorder(),
              ),

              items: const [
                DropdownMenuItem(value: "Student", child: Text("Student")),

                DropdownMenuItem(value: "Officer", child: Text("Officer")),

                DropdownMenuItem(value: "Admin", child: Text("Admin")),
              ],

              onChanged: (value) {
                setState(() {
                  selectedRole = value.toString();
                });
              },
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField(
              value: selectedStatus,

              decoration: const InputDecoration(
                labelText: "Status",
                border: OutlineInputBorder(),
              ),

              items: const [
                DropdownMenuItem(value: "Active", child: Text("Active")),

                DropdownMenuItem(value: "Disabled", child: Text("Disabled")),
              ],

              onChanged: (value) {
                setState(() {
                  selectedStatus = value.toString();
                });
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 50,

              child: ElevatedButton(
                onPressed: isSaving ? null : saveChanges,

                child: isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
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
    fullnameController.dispose();

    emailController.dispose();

    studentNumberController.dispose();

    courseController.dispose();

    yearController.dispose();

    super.dispose();
  }
}
