import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class GrowthTracking extends StatefulWidget {
  const GrowthTracking({super.key});

  @override
  State<GrowthTracking> createState() => _GrowthTrackingState();
}

class _GrowthTrackingState extends State<GrowthTracking> {

final GlobalKey heightChartKey = GlobalKey();
final GlobalKey weightChartKey = GlobalKey();
/// 🔥 NEW HEALTH DATA
List<String> achievedMilestones = [];
List<String> pendingMilestones = [];

List<String> takenVaccines = [];
List<String> pendingVaccines = [];

final List<String> allMilestones = [
  "Lifts head","Moves arms","Smiles",
  "Rolls","Sits","Crawls","Stands","Walks"
];

final List<String> allVaccines = [
  "BCG","Hep B1","OPV 0",
  "DTP1","DTP2","DTP3",
  "MMR1","MMR2"
];

/// WHO MEDIAN STANDARDS
static const Map<int, Map<String,double>> boyStandards = {
0: {"weight":3.3,"height":49.9},
1: {"weight":4.5,"height":54.7},
2: {"weight":5.6,"height":58.4},
3: {"weight":6.4,"height":61.4},
4: {"weight":7.0,"height":63.9},
5: {"weight":7.5,"height":65.9},
6: {"weight":7.9,"height":67.6},
7: {"weight":8.3,"height":69.2},
8: {"weight":8.6,"height":70.6},
9: {"weight":8.9,"height":72.0},
10: {"weight":9.2,"height":73.3},
11: {"weight":9.4,"height":74.5},
12: {"weight":9.6,"height":75.7},
13: {"weight":9.9,"height":76.9},
14: {"weight":10.1,"height":78.0},
15: {"weight":10.3,"height":79.1},
16: {"weight":10.5,"height":80.2},
17: {"weight":10.7,"height":81.2},
18: {"weight":10.9,"height":82.3},
19: {"weight":11.1,"height":83.2},
20: {"weight":11.3,"height":84.2},
21: {"weight":11.5,"height":85.1},
22: {"weight":11.8,"height":86.0},
23: {"weight":12.0,"height":86.9},
24: {"weight":12.2,"height":87.8},
25: {"weight":12.4,"height":88.7},
26: {"weight":12.6,"height":89.6},
27: {"weight":12.8,"height":90.4},
28: {"weight":13.0,"height":91.2},
29: {"weight":13.1,"height":91.8},
30: {"weight":13.3,"height":91.9},
31: {"weight":13.5,"height":92.7},
32: {"weight":13.7,"height":93.4},
33: {"weight":13.9,"height":94.1},
34: {"weight":14.1,"height":94.7},
35: {"weight":14.2,"height":95.4},
36: {"weight":14.3,"height":96.1},
37: {"weight":14.5,"height":96.7},
38: {"weight":14.7,"height":97.3},
39: {"weight":14.9,"height":97.9},
40: {"weight":15.1,"height":98.5},
41: {"weight":15.2,"height":99.1},
42: {"weight":15.4,"height":99.9},
43: {"weight":15.6,"height":100.5},
44: {"weight":15.8,"height":101.1},
45: {"weight":16.0,"height":101.7},
46: {"weight":16.1,"height":102.3},
47: {"weight":16.2,"height":102.8},
48: {"weight":16.3,"height":103.3},
};

static const Map<int, Map<String,double>> girlStandards = {
0: {"weight":3.2,"height":49.1},
1: {"weight":4.2,"height":53.7},
2: {"weight":5.1,"height":57.1},
3: {"weight":5.8,"height":59.8},
4: {"weight":6.4,"height":62.1},
5: {"weight":6.9,"height":64.0},
6: {"weight":7.3,"height":65.7},
7: {"weight":7.6,"height":67.3},
8: {"weight":7.9,"height":68.7},
9: {"weight":8.2,"height":70.1},
10: {"weight":8.5,"height":71.5},
11: {"weight":8.7,"height":72.8},
12: {"weight":8.9,"height":74.0},
13: {"weight":9.2,"height":75.2},
14: {"weight":9.4,"height":76.4},
15: {"weight":9.6,"height":77.5},
16: {"weight":9.8,"height":78.6},
17: {"weight":10.0,"height":79.7},
18: {"weight":10.2,"height":80.7},
19: {"weight":10.4,"height":81.7},
20: {"weight":10.6,"height":82.7},
21: {"weight":10.9,"height":83.7},
22: {"weight":11.1,"height":84.6},
23: {"weight":11.3,"height":85.5},
24: {"weight":11.5,"height":86.4},
25: {"weight":11.7,"height":87.3},
26: {"weight":11.9,"height":88.2},
27: {"weight":12.1,"height":89.0},
28: {"weight":12.3,"height":89.8},
29: {"weight":12.5,"height":90.4},
30: {"weight":12.7,"height":90.7},
31: {"weight":12.9,"height":91.4},
32: {"weight":13.1,"height":92.1},
33: {"weight":13.3,"height":92.9},
34: {"weight":13.5,"height":93.6},
35: {"weight":13.7,"height":94.4},
36: {"weight":13.9,"height":95.1},
37: {"weight":14.1,"height":95.7},
38: {"weight":14.3,"height":96.3},
39: {"weight":14.5,"height":96.9},
40: {"weight":14.7,"height":97.5},
41: {"weight":14.9,"height":98.1},
42: {"weight":15.0,"height":98.8},
43: {"weight":15.2,"height":99.4},
44: {"weight":15.4,"height":100.0},
45: {"weight":15.6,"height":100.6},
46: {"weight":15.8,"height":101.2},
47: {"weight":15.9,"height":101.9},
48: {"weight":16.0,"height":102.7},
};


Map<String,double> getStandardValues(int age,String gender){
Map<int,Map<String,double>> table =
gender=="Boy"?boyStandards:girlStandards;

if(age>48) age=48;
return table[age] ?? table.values.last;
}

/// AGE
int calculateAgeMonths(DateTime dob){
DateTime today=DateTime.now();
return (today.year-dob.year)*12+(today.month-dob.month);
}

/// BMI
double calculateBMI(double weight,double height){
double h=height/100;
return weight/(h*h);
}

/// HEALTH STATUS
String getHealthStatus(double weight,double stdWeight){
if(weight<stdWeight-1) return "Underweight";
if(weight>stdWeight+1) return "Overweight";
return "Normal Growth";
}

/// CAPTURE GRAPH IMAGE
Future<Uint8List?> captureChart(GlobalKey key) async {

RenderRepaintBoundary boundary =
key.currentContext!.findRenderObject() as RenderRepaintBoundary;

ui.Image image = await boundary.toImage(pixelRatio:3);

ByteData? byteData =
await image.toByteData(format: ui.ImageByteFormat.png);

return byteData?.buffer.asUint8List();
}

/// GENERATE PDF
Future<void> generatePDF(
String name,
String gender,
String age,
double height,
double weight,
double stdHeight,
double stdWeight,
double bmi,
String status
) async{

final heightImg = await captureChart(heightChartKey);
final weightImg = await captureChart(weightChartKey);

final pdf = pw.Document();

pdf.addPage(

pw.MultiPage(

build:(context)=>[

pw.Text("Baby Growth Report",
style: pw.TextStyle(
fontSize:24,
fontWeight:pw.FontWeight.bold
)),

pw.SizedBox(height:20),

pw.Text("Name : $name"),
pw.Text("Gender : $gender"),
pw.Text("Age : $age"),

pw.SizedBox(height:10),

pw.Text("Current Height : $height cm"),
pw.Text("WHO Height : $stdHeight cm"),

pw.SizedBox(height:10),

pw.Text("Current Weight : $weight kg"),
pw.Text("WHO Weight : $stdWeight kg"),

pw.SizedBox(height:10),

pw.Text("BMI : ${bmi.toStringAsFixed(2)}"),

pw.SizedBox(height:10),

pw.Text("Health Status : $status"),

pw.SizedBox(height:30),

pw.Text("Height Chart"),

if(heightImg!=null)
pw.Image(pw.MemoryImage(heightImg)),

pw.SizedBox(height:20),

pw.Text("Weight Chart"),

if(weightImg!=null)
pw.Image(pw.MemoryImage(weightImg)),

]

)

);

await Printing.layoutPdf(
onLayout:(format) async => pdf.save());
}
Future<void> loadHealthData(String dob) async {

  var mSnap = await FirebaseFirestore.instance
      .collection("milestones")
      .where("babyDob", isEqualTo: dob)
      .get();

  achievedMilestones.clear();

  for (var doc in mSnap.docs) {
    if (doc["completed"] == true) {
      achievedMilestones.add(doc.id.split("_").last);
    }
  }

  pendingMilestones =
      allMilestones.where((m) => !achievedMilestones.contains(m)).toList();

  var vSnap = await FirebaseFirestore.instance
      .collection("vaccines")
      .where("babyDob", isEqualTo: dob)
      .get();

  takenVaccines.clear();

  for (var doc in vSnap.docs) {
    if (doc["taken"] == true) {
      takenVaccines.add(doc.id.split("_").last);
    }
  }

  pendingVaccines =
      allVaccines.where((v) => !takenVaccines.contains(v)).toList();
      setState(() {});
  }
  
@override
Widget build(BuildContext context){

String userEmail=FirebaseAuth.instance.currentUser!.email!;

return Scaffold(

appBar:AppBar(
title:const Text("Growth Tracking"),
),

body:StreamBuilder<QuerySnapshot>(

stream:FirebaseFirestore.instance
.collection("babies")
.where("userEmail",isEqualTo:userEmail)
.snapshots(),

builder:(context,babySnapshot){

if(!babySnapshot.hasData){
return const Center(child:CircularProgressIndicator());
}

var baby=babySnapshot.data!.docs.first;

String name=baby["name"];
String gender=baby["gender"];

DateTime dob=(baby["dob"] as Timestamp).toDate();
WidgetsBinding.instance.addPostFrameCallback((_) {
  loadHealthData(dob.toIso8601String());
});
int ageMonths=calculateAgeMonths(dob);

int years=ageMonths~/12;
int months=ageMonths%12;

return StreamBuilder<QuerySnapshot>(

stream:FirebaseFirestore.instance
.collection("babies")
.doc(baby.id)
.collection("growth_records")
.orderBy("age")
.snapshots(),

builder:(context,growthSnapshot){

if(!growthSnapshot.hasData){
return const Center(child:CircularProgressIndicator());
}

List<FlSpot> childHeight=[];
List<FlSpot> childWeight=[];

List<FlSpot> stdHeight=[];
List<FlSpot> stdWeight=[];

double currentHeight=0;
double currentWeight=0;

for(var doc in growthSnapshot.data!.docs){

double age=(doc["age"] as num).toDouble();
double height=(doc["height"] as num).toDouble();
double weight=(doc["weight"] as num).toDouble();

var std=getStandardValues(age.toInt(),gender);

childHeight.add(FlSpot(age,height));
childWeight.add(FlSpot(age,weight));

stdHeight.add(FlSpot(age,std["height"]!));
stdWeight.add(FlSpot(age,std["weight"]!));

currentHeight=height;
currentWeight=weight;

}

var stdNow=getStandardValues(ageMonths,gender);

double bmi=calculateBMI(currentWeight,currentHeight);

String status=
getHealthStatus(currentWeight,stdNow["weight"]!);

return Padding(

padding:const EdgeInsets.all(16),

child:ListView(

children:[

Text("Baby Name : $name",
style:const TextStyle(
fontSize:18,
fontWeight:FontWeight.bold)),

Text("Gender : $gender"),

Text("Age : $years years $months months"),

const SizedBox(height:20),

Text("Current Height : $currentHeight cm"),
Text("WHO Height : ${stdNow["height"]} cm"),

const SizedBox(height:10),

Text("Current Weight : $currentWeight kg"),
Text("WHO Weight : ${stdNow["weight"]} kg"),

const SizedBox(height:10),

Text("BMI : ${bmi.toStringAsFixed(2)}"),

Text("Health Status : $status",
style:const TextStyle(
fontWeight:FontWeight.bold,
color:Colors.blue)),

const SizedBox(height:20),

ElevatedButton.icon(
icon:const Icon(Icons.picture_as_pdf),
label:const Text("Download Growth Report"),
onPressed:(){

generatePDF(
name,
gender,
"$years years $months months",
currentHeight,
currentWeight,
stdNow["height"]!,
stdNow["weight"]!,
bmi,
status
);

},
),

const SizedBox(height:30),

const Text("Height Comparison",
style:TextStyle(fontSize:18)),

RepaintBoundary(
key:heightChartKey,
child:SizedBox(
height:250,
child:LineChart(
LineChartData(
lineBarsData:[

LineChartBarData(
spots:stdHeight,
color:Colors.green,
isCurved:true),

LineChartBarData(
spots:childHeight,
color:Colors.blue,
isCurved:true),

],
),
),
),
),

const SizedBox(height:30),

const Text("Weight Comparison",
style:TextStyle(fontSize:18)),


RepaintBoundary(
  key:weightChartKey,
  child:SizedBox(
    height:250,
    child:LineChart(
      LineChartData(
        lineBarsData:[
          LineChartBarData(
            spots:stdWeight,
            color:Colors.green,
            isCurved:true),

          LineChartBarData(
            spots:childWeight,
            color:Colors.orange,
            isCurved:true),
        ],
      ),
    ),
  ),
),
],
),

);

},

);

},

),

);

}

}
