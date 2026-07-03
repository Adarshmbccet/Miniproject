import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MilestonePage extends StatefulWidget {
  final DateTime babyDob;

  const MilestonePage({super.key, required this.babyDob});

  @override
  State<MilestonePage> createState() => _MilestonePageState();
}

class _MilestonePageState extends State<MilestonePage> {

  Map<String, bool> completed = {};
  late int babyAge;

  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// 🔥 DATA UP TO 4 YEARS
  Map<int, List<Map<String, dynamic>>> milestonesByAge = {

    0: [
      {"id": "0_1", "text": "Turns head side to side", "type": "Physical"},
      {"id": "0_2", "text": "Moves hands to mouth", "type": "Physical"},
      {"id": "0_3", "text": "Crying is communication", "type": "Language"},
      {"id": "0_4", "text": "Focuses on face/light", "type": "Social"},
      {"id": "0_5", "text": "Follows moving object", "type": "Cognitive"},
    ],

    3: [
      {"id": "3_1", "text": "Opens/closes hands", "type": "Physical"},
      {"id": "3_2", "text": "Imitates sounds", "type": "Language"},
      {"id": "3_3", "text": "Smiles", "type": "Social"},
      {"id": "3_4", "text": "Looks at hands", "type": "Behavior"},
      {"id": "3_5", "text": "Follows objects", "type": "Cognitive"},
    ],

    6: [
      {"id": "6_1", "text": "Sits with support", "type": "Physical"},
      {"id": "6_2", "text": "Rolls over", "type": "Physical"},
      {"id": "6_3", "text": "Responds to name", "type": "Language"},
      {"id": "6_4", "text": "Recognizes people", "type": "Social"},
      {"id": "6_5", "text": "Understands cause-effect", "type": "Cognitive"},
    ],

    9: [
      {"id": "9_1", "text": "Sits without support", "type": "Physical"},
      {"id": "9_2", "text": "Crawls", "type": "Physical"},
      {"id": "9_3", "text": "Stranger anxiety", "type": "Social"},
      {"id": "9_4", "text": "Explores objects", "type": "Behavior"},
      {"id": "9_5", "text": "Object permanence", "type": "Cognitive"},
    ],

    12: [
      {"id": "12_1", "text": "Walks", "type": "Physical"},
      {"id": "12_2", "text": "Says mama/dada", "type": "Language"},
      {"id": "12_3", "text": "Waves bye", "type": "Social"},
      {"id": "12_4", "text": "Imitates actions", "type": "Behavior"},
      {"id": "12_5", "text": "Understands objects", "type": "Cognitive"},
    ],

    24: [
      {"id": "2y_1", "text": "Runs and jumps", "type": "Physical"},
      {"id": "2y_2", "text": "Uses 2–3 word sentences", "type": "Language"},
      {"id": "2y_3", "text": "Shows independence", "type": "Social"},
      {"id": "2y_4", "text": "Says no frequently", "type": "Behavior"},
      {"id": "2y_5", "text": "Counts objects", "type": "Cognitive"},
    ],

    36: [
      {"id": "3y_1", "text": "Runs easily", "type": "Physical"},
      {"id": "3y_2", "text": "Speaks clearly", "type": "Language"},
      {"id": "3y_3", "text": "Uses polite words", "type": "Social"},
      {"id": "3y_4", "text": "Shows curiosity", "type": "Behavior"},
      {"id": "3y_5", "text": "Understands size differences", "type": "Cognitive"},
    ],

    48: [
      {"id": "4y_1", "text": "Jumps and balances", "type": "Physical"},
      {"id": "4y_2", "text": "Uses full sentences", "type": "Language"},
      {"id": "4y_3", "text": "Plays in groups", "type": "Social"},
      {"id": "4y_4", "text": "Independent behavior", "type": "Behavior"},
      {"id": "4y_5", "text": "Understands time", "type": "Cognitive"},
    ],
  };

  @override
  void initState() {
    super.initState();

    babyAge = getAge(widget.babyDob);

    initNotification();
    loadData();

    Future.delayed(const Duration(seconds: 2), () {
      checkMissedMilestones();
    });
  }

  int getAge(DateTime dob) {
    final now = DateTime.now();
    return (now.year - dob.year) * 12 + (now.month - dob.month);
  }

  void initNotification() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await notificationsPlugin.initialize(settings);
  }

  /// 📊 PROGRESS
  double getProgress() {
    int total = milestonesByAge.values.expand((e) => e).length;

    int done = milestonesByAge.values
        .expand((e) => e)
        .where((m) => completed[m["id"]] == true)
        .length;

    return total == 0 ? 0 : done / total;
  }

  Future<void> saveMilestone(String id, bool value) async {
    await FirebaseFirestore.instance
        .collection("milestones")
        .doc("${widget.babyDob}_$id")
        .set({
      "completed": value,
      "userEmail": FirebaseAuth.instance.currentUser!.email,
    });
  }

  Future<void> loadData() async {
    var snapshot = await FirebaseFirestore.instance
        .collection("milestones")
        .where("userEmail",
            isEqualTo: FirebaseAuth.instance.currentUser!.email)
        .get();

    for (var doc in snapshot.docs) {
      completed[doc.id.split("_").last] = doc["completed"];
    }

    setState(() {});
  }

  bool isPastDue(String id) {
    for (var entry in milestonesByAge.entries) {
      for (var m in entry.value) {
        if (m["id"] == id) {
          return babyAge > entry.key;
        }
      }
    }
    return false;
  }

  void checkMissedMilestones() {
    milestonesByAge.forEach((age, list) {
      for (var m in list) {
        if (completed[m["id"]] != true && babyAge > age) {
          notificationsPlugin.show(
            m["id"].hashCode,
            "⚠ Milestone Delay",
            "${m["text"]} is delayed",
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'milestone_channel',
                'Milestone Alerts',
                importance: Importance.max,
                priority: Priority.high,
              ),
            ),
          );
        }
      }
    });
  }

  Widget milestoneCard(String age, List<Map<String, dynamic>> list) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(age,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),

            ...list.map((m) {

              String key = m["id"];
              bool done = completed[key] ?? false;

              return Row(
                children: [
                  Checkbox(
                    value: done,
                    onChanged: (val) async {
                      setState(() {
                        completed[key] = val!;
                      });
                      await saveMilestone(key, val!);
                    },
                  ),
                  Expanded(child: Text("${m["type"]}: ${m["text"]}")),
                  if (!done && isPastDue(key))
                    const Text("⚠", style: TextStyle(color: Colors.red))
                ],
              );
            })
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Milestones")),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          /// 📊 PROGRESS TRACKER
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text("Milestone Progress",
                      style: TextStyle(fontWeight: FontWeight.bold)),

                  const SizedBox(height: 10),

                  LinearProgressIndicator(value: getProgress()),

                  const SizedBox(height: 10),

                  Text("${(getProgress() * 100).toStringAsFixed(1)}% completed"),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// 🔍 IMAGE
          InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Image.asset("assets/milestone.png"),
          ),

          const SizedBox(height: 16),

          ...milestonesByAge.entries.map((entry) {
            if (babyAge < entry.key) return const SizedBox();

            return milestoneCard("${entry.key} Months", entry.value);
          }).toList(),
        ],
      ),
    );
  }
}