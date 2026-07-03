import 'package:flutter/material.dart';

class CareGuidelinesPage extends StatelessWidget {
  const CareGuidelinesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Care Guidelines"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 🍼 Hygiene Section
            _sectionCard(
              icon: Icons.clean_hands,
              title: "Hygiene Guidance",
              content: [
                "Bathe baby with lukewarm water daily.",
                "Change diapers frequently to prevent rashes.",
                "Use mild, baby-safe soap and shampoo.",
                "Sterilize feeding bottles regularly.",
                "Keep baby nails trimmed.",
                "Wash hands before handling baby.",
              ],
            ),

            const SizedBox(height: 16),

            /// 😴 Sleep & Safety Section
            _sectionCard(
              icon: Icons.bedtime,
              title: "Sleep & Safety Advice",
              content: [
                "Always place baby on back while sleeping.",
                "Use firm mattress without pillows or toys.",
                "Maintain calm sleep environment.",
                "Never leave baby unattended on beds.",
                "Use crib safety rails.",
                "Avoid soft surfaces for sleeping.",
              ],
            ),

            const SizedBox(height: 16),

            /// 🥗 Nutrition Section
            _sectionCard(
              icon: Icons.restaurant,
              title: "Nutrition & Feeding Tips",
              content: [
                "Breastfeeding recommended for first 6 months.",
                "Feed newborns every 2–3 hours.",
                "Burp baby after feeding.",
                "Introduce solid foods after 6 months.",
                "Avoid honey before 1 year.",
                "Monitor growth regularly.",
              ],
            ),

            const SizedBox(height: 16),

            /// 🏥 Health Monitoring Section
            _sectionCard(
              icon: Icons.health_and_safety,
              title: "Health Monitoring",
              content: [
                "Follow vaccination schedule strictly.",
                "Monitor fever or unusual symptoms.",
                "Track developmental milestones.",
                "Visit pediatrician regularly.",
                "Seek medical help if breathing issues occur.",
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Reusable Section Card Widget
  Widget _sectionCard({
    required IconData icon,
    required String title,
    required List<String> content,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...content.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text("• $item"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}