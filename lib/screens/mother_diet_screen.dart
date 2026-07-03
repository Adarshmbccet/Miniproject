import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MotherDietScreen extends StatefulWidget {
  const MotherDietScreen({super.key});

  @override
  State<MotherDietScreen> createState() => _MotherDietScreenState();
}

class _MotherDietScreenState extends State<MotherDietScreen>
    with SingleTickerProviderStateMixin {

  Map<String, bool> completed = {};
  late TabController _tabController;

  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// 🔥 DATA
  final List<Map<String, String>> pregnancyDiet = [
    {"id": "m1", "title": "Month 1", "food": "Spinach, Orange, Groundnuts", "nutrients": "Folic Acid", "benefit": "Brain development"},
    {"id": "m2", "title": "Month 2", "food": "Egg, Banana, Whole grains", "nutrients": "Protein, Vit B6", "benefit": "Organ development"},
    {"id": "m3", "title": "Month 3", "food": "Dal, Broccoli, Milk", "nutrients": "Iron, Calcium", "benefit": "Prevents anemia"},
    {"id": "m4", "title": "Month 4", "food": "Milk, Curd, Ragi", "nutrients": "Calcium, Protein", "benefit": "Bone formation"},
    {"id": "m5", "title": "Month 5", "food": "Fish, Pulses", "nutrients": "Protein, Omega-3", "benefit": "Brain growth"},
    {"id": "m6", "title": "Month 6", "food": "Leafy veg, Dates", "nutrients": "Iron, Fiber", "benefit": "Prevents constipation"},
    {"id": "m7", "title": "Month 7", "food": "Nuts, Seeds", "nutrients": "Healthy fats", "benefit": "Brain development"},
    {"id": "m8", "title": "Month 8", "food": "Rice, Chapati, Veg", "nutrients": "Carbs", "benefit": "Energy"},
    {"id": "m9", "title": "Month 9", "food": "Fruits, Milk", "nutrients": "Vitamins", "benefit": "Final growth"},
  ];

  final List<Map<String, String>> lactationDiet = [
    {"id": "l1", "title": "Milk Boost", "food": "Milk, Garlic, Methi, Oats", "nutrients": "Calcium, Protein", "benefit": "Increase milk"},
    {"id": "l2", "title": "Hydration", "food": "Water, Coconut water", "nutrients": "Fluids", "benefit": "Milk flow"},
    {"id": "l3", "title": "Protein", "food": "Egg, Fish, Pulses", "nutrients": "Protein", "benefit": "Recovery"},
  ];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    initNotification();
    loadProgress();
    scheduleDailyReminder();
  }

  /// 🔔 Notification Init
  void initNotification() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await notificationsPlugin.initialize(
        const InitializationSettings(android: android));
  }

  /// 🔔 Daily Reminder (MODERN)
  void scheduleDailyReminder() async {
    await notificationsPlugin.periodicallyShow(
      0,
      "🤱 Diet Reminder",
      "Eat healthy & stay hydrated today!",
      RepeatInterval.daily,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'diet_channel',
          'Diet Reminder',
          importance: Importance.max,
        ),
      ),
    );
  }

  /// 💾 Save progress locally
  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    completed.forEach((key, value) {
      prefs.setBool(key, value);
    });
  }

  /// 💾 Load progress
  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    for (var d in [...pregnancyDiet, ...lactationDiet]) {
      completed[d["id"]!] = prefs.getBool(d["id"]!) ?? false;
    }

    setState(() {});
  }

  /// 📊 Progress
  double getProgress() {
    int total = pregnancyDiet.length + lactationDiet.length;

    int done = completed.values.where((v) => v).length;

    return total == 0 ? 0 : done / total;
  }

  /// 🔥 UI CARD
  Widget buildCard(Map<String, String> d) {
    bool done = completed[d["id"]] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Checkbox(
          value: done,
          onChanged: (val) async {
            setState(() {
              completed[d["id"]!] = val!;
            });
            await saveProgress();
          },
        ),
        title: Text(d["title"]!,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("🍽 ${d["food"]}"),
            Text("🥗 ${d["nutrients"]}"),
            Text("💪 ${d["benefit"]}"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mother Diet Guide"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Pregnancy"),
            Tab(text: "Lactation"),
          ],
        ),
      ),

      body: Column(
        children: [

          /// 📊 Progress Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                LinearProgressIndicator(value: getProgress()),
                const SizedBox(height: 6),
                Text("${(getProgress() * 100).toStringAsFixed(0)}% completed"),
              ],
            ),
          ),

          /// 🔥 Tabs Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [

                /// Pregnancy
                ListView(
                  padding: const EdgeInsets.all(12),
                  children: pregnancyDiet.map(buildCard).toList(),
                ),

                /// Lactation
                ListView(
                  padding: const EdgeInsets.all(12),
                  children: lactationDiet.map(buildCard).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}