import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'role_screen.dart';
import 'dashboard_screen.dart';

class DashboardLoader extends StatefulWidget {
  const DashboardLoader({super.key});

  @override
  State<DashboardLoader> createState() => _DashboardLoaderState();
}

class _DashboardLoaderState extends State<DashboardLoader> {

  @override
  void initState() {
    super.initState();
    checkRole();
  }

  Future<void> checkRole() async {

    String email = FirebaseAuth.instance.currentUser!.email!;

    var roleData = await FirebaseFirestore.instance
        .collection("users")
        .doc(email)
        .get();

    if (!mounted) return;

    /// Role not selected
    if (!roleData.exists) {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const RoleScreen(),
        ),
      );

    } else {

      /// Role already selected → Go to Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
        ),
      );

    }

  }

  @override
  Widget build(BuildContext context) {

    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );

  }

}