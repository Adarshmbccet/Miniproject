import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main_dashboard.dart';

class EditBabyPage extends StatefulWidget {
  const EditBabyPage({super.key});

  @override
  State<EditBabyPage> createState() => _EditBabyPageState();
}

class _EditBabyPageState extends State<EditBabyPage> {

  final nameController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  String gender = "Boy";
  DateTime? selectedDate;

  String docId = "";

  @override
  void initState() {
    super.initState();
    loadBabyData();
  }

  /// 🔥 LOAD BABY DATA
  Future<void> loadBabyData() async {

    String email = FirebaseAuth.instance.currentUser!.email!;

    var snapshot = await FirebaseFirestore.instance
        .collection("babies")
        .where("userEmail", isEqualTo: email)
        .get();

    if (snapshot.docs.isNotEmpty) {

      var baby = snapshot.docs.first;

      docId = baby.id;

      nameController.text = baby["name"] ?? "";
      gender = baby["gender"] ?? "Boy";

      if (baby["dob"] != null) {
        selectedDate = (baby["dob"] as Timestamp).toDate();
      }

      /// 🔥 Load latest growth safely
      var growthSnapshot = await FirebaseFirestore.instance
          .collection("babies")
          .doc(docId)
          .collection("growth_records")
          .orderBy("age", descending: true)
          .limit(1)
          .get();

      if (growthSnapshot.docs.isNotEmpty) {
        var growth = growthSnapshot.docs.first;

        heightController.text = (growth["height"] ?? "").toString();
        weightController.text = (growth["weight"] ?? "").toString();
      }

      setState(() {});
    }
  }

  /// 🔥 CALCULATE AGE
  int calculateAgeInMonths(DateTime dob) {
    final now = DateTime.now();
    return (now.year - dob.year) * 12 + (now.month - dob.month);
  }

  /// 🔥 UPDATE BABY + REFRESH DASHBOARD
  Future<void> updateBaby() async {

    if (selectedDate == null ||
        nameController.text.trim().isEmpty ||
        heightController.text.trim().isEmpty ||
        weightController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    double? height = double.tryParse(heightController.text);
    double? weight = double.tryParse(weightController.text);

    if (height == null || weight == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid height and weight")),
      );
      return;
    }

    /// 🔥 UPDATE BABY INFO
    await FirebaseFirestore.instance
        .collection("babies")
        .doc(docId)
        .update({

      "name": nameController.text.trim(),
      "gender": gender,
      "dob": Timestamp.fromDate(selectedDate!),

    });

    /// 🔥 CALCULATE AGE
    int ageMonths = calculateAgeInMonths(selectedDate!);

    /// 🔥 ADD NEW GROWTH RECORD
    await FirebaseFirestore.instance
        .collection("babies")
        .doc(docId)
        .collection("growth_records")
        .add({

      "age": ageMonths,
      "height": height,
      "weight": weight,
      "date": Timestamp.now(),

    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Baby details updated")),
    );

    /// 🔥 VERY IMPORTANT → REFRESH DASHBOARD WITH NEW DOB
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => MainDashboard(
          babyDob: selectedDate!,
        ),
      ),
      (route) => false,
    );
  }

  /// 🔹 DATE PICKER
  Future<void> pickDate() async {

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
      appBar: AppBar(title: const Text("Edit Baby Details")),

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

              const SizedBox(height: 15),

              /// HEIGHT
              TextField(
                controller: heightController,
                decoration: const InputDecoration(
                  labelText: "Height (cm)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 15),

              /// WEIGHT
              TextField(
                controller: weightController,
                decoration: const InputDecoration(
                  labelText: "Weight (kg)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 20),

              /// DOB
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  Text(
                    selectedDate == null
                        ? "Select DOB"
                        : "DOB: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                  ),

                  ElevatedButton(
                    onPressed: pickDate,
                    child: const Text("Choose Date"),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// GENDER
              DropdownButtonFormField<String>(
                value: gender,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Gender",
                ),
                items: const [
                  DropdownMenuItem(value:"Boy",child:Text("Boy")),
                  DropdownMenuItem(value:"Girl",child:Text("Girl")),
                ],
                onChanged: (value){
                  setState(() {
                    gender = value!;
                  });
                },
              ),

              const SizedBox(height: 25),

              /// BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: updateBaby,
                  child: const Text("Update"),
                ),
              )

            ],
          ),
        ),
      ),
    );
  }
}