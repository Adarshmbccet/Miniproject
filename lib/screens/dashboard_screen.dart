import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'baby_diet_screen.dart';
import 'mother_diet_screen.dart';
import 'theme_screen.dart';
import 'baby_form_screen.dart';
import 'login_screen.dart';
import 'main_dashboard.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  /// ✅ CHECK BABY DATA + PASS DOB
  Future<void> openBabySection(BuildContext context) async {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    String email = user.email!;

    var babyData = await FirebaseFirestore.instance
        .collection("babies")
        .where("userEmail", isEqualTo: email)
        .get();

    if (!context.mounted) return;

    /// 🔴 IF BABY NOT SAVED → OPEN FORM
    if (babyData.docs.isEmpty) {

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const BabyFormScreen(),
        ),
      );

    } else {

      /// ✅ GET BABY DOB FROM FIRESTORE
      var data = babyData.docs.first.data();

      Timestamp dobTimestamp = data['dob']; // 🔥 make sure field name is 'dob'
      DateTime babyDob = dobTimestamp.toDate();

      /// ✅ PASS DOB TO MAIN DASHBOARD
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MainDashboard(babyDob: babyDob),
        ),
      );

    }

  }

  @override
  Widget build(BuildContext context) {

    final User? user = FirebaseAuth.instance.currentUser;

    /// SAFETY CHECK
    if (user == null) {

      Future.microtask(() {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      });

      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(

      appBar: AppBar(
        title: const Text("Dashboard"),
        centerTitle: true,
        actions: [

          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {

              await FirebaseAuth.instance.signOut();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );

            },
          )

        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            /// USER EMAIL
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                "Logged in as: ${user.email}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,

                children: [

                  _card(
                    context,
                    "Baby Diet",
                    Icons.child_care,
                    const BabyDietScreen()
                  ),

                  _card(
                    context,
                    "Mother Diet",
                    Icons.family_restroom,
                    const MotherDietScreen(),
                  ),

                  _card(
                    context,
                    "Theme",
                    Icons.dark_mode,
                    const ThemeScreen(),
                  ),

                  /// ✅ BABY FORM / DASHBOARD LOGIC
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => openBabySection(context),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit, size: 40),
                          SizedBox(height: 10),
                          Text(
                            "Baby Form",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),

                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    String title,
    IconData icon,
    Widget screen,
  ) {

    return InkWell(
      borderRadius: BorderRadius.circular(12),

      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },

      child: Card(
        elevation: 4,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(icon, size: 40),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            )

          ],
        ),
      ),
    );
  }
}