import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'growth_tracking.dart';
import 'milestone.dart';
import 'vaccination.dart';
import 'help_support.dart';
import 'care_guidelines.dart';
import 'edit_baby.dart';

class MainDashboard extends StatefulWidget {
  final DateTime babyDob;

  const MainDashboard({super.key, required this.babyDob});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {

  final FlutterLocalNotificationsPlugin localNotifications =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();

    initLocalNotification();
    saveFCMToken();
    setupForegroundNotification();
  }

  /// 🔔 INIT LOCAL NOTIFICATION
  void initLocalNotification() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await localNotifications.initialize(settings);
  }

  /// 🔥 SAVE FCM TOKEN
  Future<void> saveFCMToken() async {

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String? token = await FirebaseMessaging.instance.getToken();

    if (token != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .set({
        "fcmToken": token,
      }, SetOptions(merge: true));

      print("📱 FCM Token Saved: $token");
    }
  }

  /// 🔥 FOREGROUND NOTIFICATION (IMPORTANT FIX)
  void setupForegroundNotification() {

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {

      if (message.notification != null) {

        showLocalNotification(
          message.notification!.title ?? "Notification",
          message.notification!.body ?? "",
        );
      }
    });
  }

  /// 🔔 SHOW REAL NOTIFICATION (NOT SNACKBAR)
  Future<void> showLocalNotification(String title, String body) async {

    const androidDetails = AndroidNotificationDetails(
      'dashboard_channel',
      'Dashboard Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await localNotifications.show(
      0,
      title,
      body,
      details,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Baby Dashboard"),
        centerTitle: true,
      ),

      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,

        children: [

          dashboardCard(
            context,
            "Growth Tracking",
            Icons.show_chart,
            GrowthTracking(),
          ),

          dashboardCard(
            context,
            "Milestones",
            Icons.flag,
            MilestonePage(babyDob: widget.babyDob),
          ),

          dashboardCard(
            context,
            "Vaccination",
            Icons.vaccines,
            VaccinationPage(babyDob: widget.babyDob),
          ),
          dashboardCard(
            context,
            "Help & Support",
            Icons.support_agent,
            HelpSupportPage(),
          ),

          dashboardCard(
            context,
            "Care Guidelines",
            Icons.favorite,
            CareGuidelinesPage(),
          ),

          dashboardCard(
            context,
            "Edit Baby Details",
            Icons.edit,
            const EditBabyPage(),
          ),

        ],
      ),
    );
  }

  Widget dashboardCard(
    BuildContext context,
    String title,
    IconData icon,
    Widget page,
  ) {

    return Card(
      elevation: 4,

      child: InkWell(
        borderRadius: BorderRadius.circular(10),

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(icon, size: 40, color: Colors.blue),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}