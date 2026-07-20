import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/firestore_service.dart';
import 'edit_user.dart';
import 'create_user.dart';

class UserManagement extends StatefulWidget {
  const UserManagement({super.key});

  @override
  State<UserManagement> createState() => _UserManagementState();
}

class _UserManagementState extends State<UserManagement> {
  final FirestoreService firestore = FirestoreService.instance;

  void deleteUser(UserModel user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Delete Account?",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        content: Text(
          "Are you sure you want to delete ${user.fullname}'s account?",
        ),

        actionsPadding: const EdgeInsets.fromLTRB(15, 0, 15, 15),

        actions: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                    ),

                    onPressed: () {
                      Navigator.pop(context);
                    },

                    child: const Text("Cancel"),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),

                    onPressed: () async {
                      try {
                        await firestore.deleteUser(user.id);

                        if (!mounted) return;

                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Account Deleted Successfully"),
                          ),
                        );
                      } catch (e) {
                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Delete Failed: $e")),
                        );
                      }
                    },

                    child: const Text("Delete"),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void disableUser(UserModel user) async {
    await firestore.updateUserStatus(user.id, "Disabled");

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Account Disabled")));
  }

  void enableUser(UserModel user) async {
    await firestore.updateUserStatus(user.id, "Active");

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Account Enabled")));
  }

  void editUser(UserModel user) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditUser(user: user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Users")),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateUser()),
          );

          if (!mounted) return;
          setState(() {});
        },
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: firestore.getUsers(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("No users found", style: TextStyle(fontSize: 18)),
            );
          }

          final users = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(15),

            itemCount: users.length,

            itemBuilder: (context, index) {
              final user = users[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 15),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(15),

                  boxShadow: const [
                    BoxShadow(blurRadius: 5, color: Colors.black12),
                  ],
                ),

                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,

                    child: Text(
                      user.fullname.substring(0, 1).toUpperCase(),

                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  title: Text(
                    user.fullname,

                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(user.email),

                      Text(
                        "${user.role} • ${user.status}",

                        style: TextStyle(
                          color: user.status == "Active"
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),

                  trailing: PopupMenuButton(
                    icon: const Icon(Icons.more_vert),

                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: "edit",

                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.blue),

                            SizedBox(width: 10),

                            Text("Edit Details"),
                          ],
                        ),
                      ),

                      PopupMenuItem(
                        value: "disable",

                        child: Row(
                          children: [
                            Icon(
                              user.status == "Active"
                                  ? Icons.block
                                  : Icons.check_circle,

                              color: user.status == "Active"
                                  ? Colors.orange
                                  : Colors.green,
                            ),

                            const SizedBox(width: 10),

                            Text(
                              user.status == "Active"
                                  ? "Disable Account"
                                  : "Enable Account",
                            ),
                          ],
                        ),
                      ),

                      const PopupMenuItem(
                        value: "delete",

                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),

                            SizedBox(width: 10),

                            Text("Delete Account"),
                          ],
                        ),
                      ),
                    ],

                    onSelected: (value) {
                      if (value == "edit") {
                        editUser(user);
                      } else if (value == "delete") {
                        deleteUser(user);
                      } else if (value == "disable") {
                        if (user.status == "Active") {
                          disableUser(user);
                        } else {
                          enableUser(user);
                        }
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
