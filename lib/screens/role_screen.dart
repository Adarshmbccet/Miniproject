import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard_screen.dart';

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  /// Logout
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pop(context);
  }

  /// Save role in Firestore
  Future<void> _saveRole(BuildContext context, String role) async {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.email);

    final doc = await docRef.get();

    /// If role already exists skip saving
    if (!doc.exists) {

      await docRef.set({
        'email': user.email,
        'role': role,
      });

    }

    if (!context.mounted) return;

    Navigator.pushReplacement(
      context,
      
      
  MaterialPageRoute(
    builder: (_) => const DashboardScreen(),
  ),
);
    

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Select Role"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),

      body: Center(

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            /// Parent Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
              ),

              onPressed: () => _saveRole(context, "Parent"),

              child: const Text("Parent"),
            ),

            const SizedBox(height: 20),

            /// Guardian Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
              ),

              onPressed: () => _saveRole(context, "Guardian"),

              child: const Text("Guardian"),
            ),

            const SizedBox(height: 40),

            /// Logout Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
              ),

              onPressed: () => _logout(context),

              child: const Text("Logout"),
            ),

          ],

        ),

      ),

    );

  }

}