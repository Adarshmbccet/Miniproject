import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VaccinationPage extends StatefulWidget {
  final DateTime babyDob;

  const VaccinationPage({super.key, required this.babyDob});

  @override
  State<VaccinationPage> createState() => _VaccinationPageState();
}

class _VaccinationPageState extends State<VaccinationPage> {

  Map<String, bool> taken = {};
  late int babyAge;

  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// 🔥 FULL DATA
  List<Map<String, dynamic>> vaccines = [

  /// 🔴 PREGNANCY (optional)
  {"name": "TT-1", "age": -1, "when": "Early pregnancy", "dose": "0.5 ml", "route": "IM", "site": "Upper Arm"},
  {"name": "TT-2", "age": -1, "when": "4 weeks after TT-1", "dose": "0.5 ml", "route": "IM", "site": "Upper Arm"},

  /// 🔥 BIRTH
  {"name": "BCG", "age": 0, "when": "At birth", "dose": "0.1 ml", "route": "Intradermal", "site": "Left Upper Arm"},
  {"name": "Hepatitis B Birth", "age": 0, "when": "Within 24 hrs", "dose": "0.5 ml", "route": "IM", "site": "Thigh"},
  {"name": "OPV-0", "age": 0, "when": "At birth", "dose": "2 drops", "route": "Oral", "site": "Oral"},

  /// 🔥 6, 10, 14 WEEKS
  {"name": "Pentavalent-1", "age": 6, "when": "6 weeks", "dose": "0.5 ml", "route": "IM", "site": "Thigh"},
  {"name": "Pentavalent-2", "age": 10, "when": "10 weeks", "dose": "0.5 ml", "route": "IM", "site": "Thigh"},
  {"name": "Pentavalent-3", "age": 14, "when": "14 weeks", "dose": "0.5 ml", "route": "IM", "site": "Thigh"},

  {"name": "OPV-1", "age": 6, "when": "6 weeks", "dose": "2 drops", "route": "Oral", "site": "Oral"},
  {"name": "OPV-2", "age": 10, "when": "10 weeks", "dose": "2 drops", "route": "Oral", "site": "Oral"},
  {"name": "OPV-3", "age": 14, "when": "14 weeks", "dose": "2 drops", "route": "Oral", "site": "Oral"},

  {"name": "Rotavirus-1", "age": 6, "when": "6 weeks", "dose": "5 drops", "route": "Oral", "site": "Oral"},
  {"name": "Rotavirus-2", "age": 10, "when": "10 weeks", "dose": "5 drops", "route": "Oral", "site": "Oral"},
  {"name": "Rotavirus-3", "age": 14, "when": "14 weeks", "dose": "5 drops", "route": "Oral", "site": "Oral"},

  {"name": "IPV-1", "age": 6, "when": "6 weeks", "dose": "0.1 ml", "route": "Intradermal", "site": "Right Upper Arm"},
  {"name": "IPV-2", "age": 14, "when": "14 weeks", "dose": "0.1 ml", "route": "Intradermal", "site": "Right Upper Arm"},

  /// 🔥 9 MONTHS
  {"name": "MR-1", "age": 9, "when": "9 months", "dose": "0.5 ml", "route": "SC", "site": "Right Upper Arm"},
  {"name": "JE-1", "age": 9, "when": "9 months", "dose": "0.5 ml", "route": "SC", "site": "Left Upper Arm"},
  {"name": "Vitamin A-1", "age": 9, "when": "9 months", "dose": "1 ml", "route": "Oral", "site": "Oral"},

  /// 🔥 16–24 MONTHS
  {"name": "DPT Booster-1", "age": 18, "when": "16–24 months", "dose": "0.5 ml", "route": "IM", "site": "Thigh"},
  {"name": "MR-2", "age": 18, "when": "16–24 months", "dose": "0.5 ml", "route": "SC", "site": "Right Upper Arm"},
  {"name": "OPV Booster", "age": 18, "when": "16–24 months", "dose": "2 drops", "route": "Oral", "site": "Oral"},
  {"name": "JE-2", "age": 18, "when": "16–24 months", "dose": "0.5 ml", "route": "SC", "site": "Left Upper Arm"},
  {"name": "Vitamin A-2", "age": 18, "when": "16–18 months", "dose": "2 ml", "route": "Oral", "site": "Oral"},

  /// 🔥 VITAMIN A (REPEATED)
  {"name": "Vitamin A-3", "age": 24, "when": "2 years", "dose": "2 ml", "route": "Oral", "site": "Oral"},
  {"name": "Vitamin A-4", "age": 30, "when": "2.5 years", "dose": "2 ml", "route": "Oral", "site": "Oral"},
  {"name": "Vitamin A-5", "age": 36, "when": "3 years", "dose": "2 ml", "route": "Oral", "site": "Oral"},
  {"name": "Vitamin A-6", "age": 42, "when": "3.5 years", "dose": "2 ml", "route": "Oral", "site": "Oral"},
  {"name": "Vitamin A-7", "age": 48, "when": "4 years", "dose": "2 ml", "route": "Oral", "site": "Oral"},

  /// 🔥 5 YEARS
  {"name": "DPT Booster-2", "age": 60, "when": "5 years", "dose": "0.5 ml", "route": "IM", "site": "Upper Arm"},

];
  @override
  void initState() {
    super.initState();

    babyAge = getAge(widget.babyDob);

    initNotification();
    loadData();

    Future.delayed(const Duration(seconds: 2), () {
      checkMissedVaccines();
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

  /// 🔥 PROGRESS CALCULATION
  double getProgress() {
    int total = vaccines.length;

    int completedCount = vaccines.where((v) {
      return taken[v["name"]] == true;
    }).length;

    return total == 0 ? 0 : completedCount / total;
  }

  Future<void> saveVaccine(String v, bool value) async {
    await FirebaseFirestore.instance
        .collection("vaccines")
        .doc("${widget.babyDob}_$v")
        .set({
      "taken": value,
      "userEmail": FirebaseAuth.instance.currentUser!.email,
    });
  }

  Future<void> loadData() async {
    var snapshot = await FirebaseFirestore.instance
        .collection("vaccines")
        .where("userEmail",
            isEqualTo: FirebaseAuth.instance.currentUser!.email)
        .get();

    for (var doc in snapshot.docs) {
      String key = doc.id.split("_").last;
      taken[key] = doc["taken"];
    }

    setState(() {});
  }

  void checkMissedVaccines() {
    for (var v in vaccines) {
      if (taken[v["name"]] != true && babyAge > v["age"]) {
        notificationsPlugin.show(
          v["name"].hashCode,
          "⚠ Vaccination Delayed",
          "${v["name"]} is delayed. Consult doctor.",
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'vaccine_channel',
              'Vaccine Alerts',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
        );
      }
    }
  }

  Widget vaccineCard(Map<String, dynamic> v) {

    bool done = taken[v["name"]] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              children: [

                Checkbox(
                  value: done,
                  onChanged: (val) async {
                    setState(() {
                      taken[v["name"]] = val!;
                    });

                    await saveVaccine(v["name"], val!);
                  },
                ),

                Expanded(
                  child: Text(
                    v["name"],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold),
                  ),
                ),

                if (!done && babyAge > v["age"])
                  const Text("⚠ Delayed",
                      style: TextStyle(color: Colors.red)),
              ],
            ),

            Text("📅 When: ${v["when"]}"),
            Text("💉 Dose: ${v["dose"]}"),
            Text("🔄 Route: ${v["route"]}"),
            Text("📍 Site: ${v["site"]}"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Vaccination")),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          /// 📊 PROGRESS TRACKER
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    "Vaccination Progress",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  LinearProgressIndicator(
                    value: getProgress(),
                    minHeight: 8,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "${(getProgress() * 100).toStringAsFixed(1)}% completed",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  Text(
                    "${taken.values.where((v) => v).length} of ${vaccines.length} vaccines taken",
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// 🔥 ZOOMABLE IMAGE
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [

                  const Text(
                    "Government Vaccination Schedule",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 10),

                  InteractiveViewer(
                    panEnabled: true,
                    minScale: 1,
                    maxScale: 4,
                    child: Image.asset(
                      "assets/image.png",
                      fit: BoxFit.contain,
                    ),
                  ),

                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          ...vaccines.map((v) {

            if (babyAge < v["age"]) return const SizedBox();

            return vaccineCard(v);

          }).toList(),

        ],
      ),
    );
  }
}