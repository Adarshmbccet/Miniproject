import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main_dashboard.dart';

class BabyFormScreen extends StatefulWidget {
  const BabyFormScreen({super.key});

  @override
  State<BabyFormScreen> createState() => _BabyFormScreenState();
}

class _BabyFormScreenState extends State<BabyFormScreen> {

  final nameController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  String gender = "Boy";
  DateTime? selectedDate;

  /// 🔥 CALCULATE AGE
  int calculateAgeInMonths(DateTime dob) {
    final now = DateTime.now();
    return (now.year - dob.year) * 12 + (now.month - dob.month);
  }

  /// 🔥 SAVE BABY DETAILS
  Future<void> saveBabyDetails() async {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    try {

      double? height = double.tryParse(heightController.text);
      double? weight = double.tryParse(weightController.text);

      if (height == null || weight == null) {
        throw Exception("Invalid height/weight");
      }

      /// 🔥 CREATE BABY DOCUMENT
      DocumentReference babyDoc =
          await FirebaseFirestore.instance.collection('babies').add({

        "userEmail": user.email,
        "name": nameController.text.trim(),
        "gender": gender,
        "dob": Timestamp.fromDate(selectedDate!),
        "createdAt": Timestamp.now(),

      });

      /// 🔥 CALCULATE AGE
      int ageMonths = calculateAgeInMonths(selectedDate!);

      /// 🔥 SAVE FIRST GROWTH RECORD
      await babyDoc.collection("growth_records").add({

        "age": ageMonths,
        "height": height,
        "weight": weight,
        "date": Timestamp.now(),

      });

    } catch (e) {

      print("Error saving baby details: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error saving baby details")),
      );
    }
  }

  /// 🔹 DATE PICKER
  Future<void> pickDate(BuildContext context) async {

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Baby Details")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: SingleChildScrollView(
          child: Column(
            children: [

              /// NAME
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Baby Name",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              /// HEIGHT
              TextField(
                controller: heightController,
                decoration: const InputDecoration(
                  labelText: "Height (cm)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 10),

              /// WEIGHT
              TextField(
                controller: weightController,
                decoration: const InputDecoration(
                  labelText: "Weight (kg)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 15),

              /// DOB
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Text(
                    selectedDate == null
                        ? "Select Date of Birth"
                        : "DOB: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                    style: const TextStyle(fontSize: 16),
                  ),

                  ElevatedButton(
                    onPressed: () => pickDate(context),
                    child: const Text("Choose Date"),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              /// GENDER
              DropdownButtonFormField<String>(
                value: gender,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Gender",
                ),
                items: const [
                  DropdownMenuItem(value: "Boy", child: Text("Boy")),
                  DropdownMenuItem(value: "Girl", child: Text("Girl")),
                ],
                onChanged: (value) {
                  setState(() {
                    gender = value!;
                  });
                },
              ),

              const SizedBox(height: 25),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {

                    if (nameController.text.trim().isEmpty ||
                        heightController.text.trim().isEmpty ||
                        weightController.text.trim().isEmpty ||
                        selectedDate == null) {

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please fill all baby details"),
                        ),
                      );
                      return;
                    }

                    await saveBabyDetails();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Baby details saved")),
                    );

                    /// 🔥 PASS DOB TO DASHBOARD
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MainDashboard(
                          babyDob: selectedDate!,
                        ),
                      ),
                    );
                  },
                  child: const Text("Save"),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}