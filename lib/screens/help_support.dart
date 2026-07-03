import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class HelpSupportPage extends StatelessWidget {

  final String name = "Dr Abhinav N V";
  final String designation = "Gynecologist";
  final String hospital = "MOSC Hospital, Kolenchery, Ernakulam";
  final String phone = "8606884683";

  /// 🔥 WhatsApp Link Function
  void openWhatsApp() async {
    final Uri url = Uri.parse("https://wa.me/918606884683");

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Help & Support"),
      ),

      body: Padding(
        padding: EdgeInsets.all(16),

        child: ListView(
          children: [

            /// 👨‍⚕️ DOCTOR INFO
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [

                    Icon(Icons.local_hospital, color: Colors.blue, size: 30),
                    SizedBox(width: 12),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          "Doctor",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        Text(name),
                        Text(designation),
                        Text(hospital),

                      ],
                    )

                  ],
                ),
              ),
            ),

            SizedBox(height: 10),

            /// 📞 PHONE
            Card(
              elevation: 4,
              child: ListTile(
                leading: Icon(Icons.phone, color: Colors.green),
                title: Text("Phone"),
                subtitle: Text(phone),
              ),
            ),

            /// 💬 WHATSAPP (CLICKABLE)
            Card(
              elevation: 4,
              child: ListTile(
                onTap: openWhatsApp, // 🔥 CLICKABLE
                leading: FaIcon(
                  FontAwesomeIcons.whatsapp,
                  color: Colors.green,
                ),
                title: Text("WhatsApp"),
                subtitle: Text("Chat on WhatsApp"),
              ),
            ),

            SizedBox(height: 20),

            /// 🚑 EMERGENCY
            Card(
              elevation: 4,
              child: ListTile(
                leading: Icon(Icons.local_hospital, color: Colors.red),
                title: Text("Emergency Contact"),
                subtitle: Text("108 - Ambulance"),
              ),
            ),

            /// 👶 CHILD HELPLINE
            Card(
              elevation: 4,
              child: ListTile(
                leading: Icon(Icons.child_care, color: Colors.orange),
                title: Text("Child Health Helpline"),
                subtitle: Text("1098"),
              ),
            ),

          ],
        ),
      ),
    );
  }
}