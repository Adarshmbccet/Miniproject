import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class BabyDietScreen extends StatefulWidget {
  const BabyDietScreen({super.key});

  @override
  State<BabyDietScreen> createState() => _BabyDietScreenState();
}

class _BabyDietScreenState extends State<BabyDietScreen> {

  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// 🔥 DIET DATA (FROM YOUR IMAGE)
  final List<Map<String, String>> dietData = [

    {
      "age": "0–5 Months",
      "food": "Only Breast Milk",
      "nutrients": "Complete nutrition",
      "benefit": "Immunity & full growth"
    },
    {
      "age": "6 Months",
      "food": "Breast milk + Mashed rice/dal",
      "nutrients": "Iron, Energy",
      "benefit": "Start solid foods"
    },
    {
      "age": "7 Months",
      "food": "Veg puree, Fruit mash, Ragi",
      "nutrients": "Vitamins, Iron",
      "benefit": "Growth support"
    },
    {
      "age": "8 Months",
      "food": "Soft idli, Egg yolk, Mashed fish",
      "nutrients": "Protein, Omega-3",
      "benefit": "Brain development"
    },
    {
      "age": "9 Months",
      "food": "Rice + Dal + Vegetables",
      "nutrients": "Balanced diet",
      "benefit": "Strength & immunity"
    },
    {
      "age": "10 Months",
      "food": "Soft family foods",
      "nutrients": "Protein, Iron",
      "benefit": "Prepare normal diet"
    },
    {
      "age": "1 Year",
      "food": "Rice, Egg, Milk, Fruits",
      "nutrients": "Protein, Calcium",
      "benefit": "Bone & muscle growth"
    },
    {
      "age": "2 Years",
      "food": "Rice + Dal + Vegetables",
      "nutrients": "Iron, Vitamins",
      "benefit": "Brain & immunity"
    },
    {
      "age": "3 Years",
      "food": "Chapati/Rice, Fish/Egg, Greens",
      "nutrients": "Protein, Iron",
      "benefit": "Prevents anemia"
    },
    {
      "age": "4 Years",
      "food": "Milk, Nuts, Leafy vegetables",
      "nutrients": "Healthy fats, Calcium",
      "benefit": "Strong bones & brain"
    },
    {
      "age": "5 Years",
      "food": "Balanced family diet",
      "nutrients": "All nutrients",
      "benefit": "Overall development"
    },
  ];

  @override
  void initState() {
    super.initState();
    initNotification();
    scheduleDailyReminder();
  }

  /// 🔔 INIT NOTIFICATION
  void initNotification() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await notificationsPlugin.initialize(
      const InitializationSettings(android: android),
    );
  }

  /// 🔔 DAILY REMINDER
  void scheduleDailyReminder() async {
    await notificationsPlugin.periodicallyShow(
      1,
      "👶 Baby Diet Reminder",
      "Give healthy food to your baby today 🍼",
      RepeatInterval.daily,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'baby_diet_channel',
          'Baby Diet Reminder',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Baby Diet & Nutrition")),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: dietData.length,
        itemBuilder: (context, index) {
          final d = dietData[index];

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),

            child: Padding(
              padding: const EdgeInsets.all(14),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// AGE TITLE
                  Text(
                    "👶 Child – ${d["age"]}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  /// FOOD
                  Text("🍽 Food: ${d["food"]}"),

                  const SizedBox(height: 4),

                  /// NUTRIENTS
                  Text("🥗 Nutrients: ${d["nutrients"]}"),

                  const SizedBox(height: 4),

                  /// BENEFITS
                  Text("💪 Benefit: ${d["benefit"]}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}