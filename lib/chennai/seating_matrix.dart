import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TrainingDivisionPage extends StatefulWidget {
  const TrainingDivisionPage({super.key});

  @override
  State<TrainingDivisionPage> createState() =>
      _TrainingDivisionPageState();
}

class _TrainingDivisionPageState extends State<TrainingDivisionPage>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  final String collectionName = "training_room";

  final List<String> seatIds = [
    "TE001",
    "TE002",
    "TE003",
    "TE004",
    "TE005",
    "TE006",
  ];

  Map<String, String> seatStatus = {};

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    listenSeats();
  }

  void listenSeats() {
    FirebaseFirestore.instance
        .collection(collectionName)
        .snapshots()
        .listen((snapshot) {
      for (var doc in snapshot.docs) {
        seatStatus[doc.id] = doc['status'] ?? "No System";
      }
      setState(() {});
    });
  }

  // ================= CLICK CHAIR =================
  // ================= CLICK CHAIR =================
void openSeat(String seatId) async {
  try {
    final docRef =
        FirebaseFirestore.instance.collection(collectionName).doc(seatId);

    final doc = await docRef.get();

    if (!mounted) return;

    if (doc.exists) {
      showSeatDetails(seatId, doc.data()!);
    } else {
      showSeatForm(seatId, null);
    }
  } catch (e) {
    print("Firestore Error: $e");

    if (!mounted) return;

    // If anything fails, still open empty form
    showSeatForm(seatId, null);
  }
}

  // ================= VIEW MODE =================
  void showSeatDetails(String seatId, Map<String, dynamic> data) {

    Map config = data["systemConfig"] ?? {};

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text("Seat $seatId",
            style: const TextStyle(color: Colors.orangeAccent)),
        content: SingleChildScrollView(
          child: Column(
            children: [

              buildDetail("Employee ID", data["empId"]),
              buildDetail("Employee Name", data["empName"]),
              buildDetail("Role", data["role"]),
              buildDetail("Status", data["status"]),

              const Divider(color: Colors.white24),

              buildDetail("CPU", config["cpu"]),
              buildDetail("RAM", config["ram"]),
              buildDetail("GPU", config["gpu"]),
              buildDetail("Storage", config["storage"]),
              buildDetail("Keyboard", config["keyboard"]),
              buildDetail("Mouse", config["mouse"]),
              buildDetail("Monitor", config["monitor"]),
              buildDetail("Headphones", config["headphones"]),
              buildDetail("OS", config["os"]),

              const SizedBox(height: 15),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent),
                onPressed: () {
                  Navigator.pop(context);
                  showSeatForm(seatId, data);
                },
                icon: const Icon(Icons.edit, color: Colors.black),
                label: const Text("Edit",
                    style: TextStyle(color: Colors.black)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDetail(String label, dynamic value) {
    return ListTile(
      title: Text(
        value == null || value.toString().isEmpty
            ? "Not Set"
            : value.toString(),
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Text(label,
          style: const TextStyle(color: Colors.white54)),
    );
  }

  // ================= EDIT / CREATE MODE =================
  void showSeatForm(String seatId, Map<String, dynamic>? existingData) {

    final empId =
        TextEditingController(text: existingData?["empId"] ?? "");
    final empName =
        TextEditingController(text: existingData?["empName"] ?? "");
    final role =
        TextEditingController(text: existingData?["role"] ?? "");

    Map config = existingData?["systemConfig"] ?? {};

    String cpu = config["cpu"] ?? "12 Gen i7 2.10 Ghz";
    String ram = config["ram"] ?? "16 GB";
    String gpu = config["gpu"] ?? "4 GB Nvidia GT 730";
    String storage = config["storage"] ?? "500 GB";
    String keyboard = config["keyboard"] ?? "Dell";
    String mouse = config["mouse"] ?? "Dell";
    String monitor = config["monitor"] ?? "Dell";
    String headphones = config["headphones"] ?? "NA";
    String os = config["os"] ?? "";

    String statusValue = existingData?["status"] ?? "No System";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text("Seat $seatId",
            style: const TextStyle(color: Colors.orangeAccent)),
        content: SingleChildScrollView(
          child: Column(
            children: [

              buildField("Employee ID", empId),
              buildField("Employee Name", empName),
              buildField("Role", role),

              const SizedBox(height: 10),
              const Divider(color: Colors.white24),

              const Text("System Configuration",
                  style: TextStyle(
                      color: Colors.orangeAccent,
                      fontWeight: FontWeight.bold)),

              const SizedBox(height: 10),

              buildDropdown("CPU", cpu, [
                "14 Gen i7 2.10Ghz",
                "12 Gen i7 2.10 Ghz",
                "10 Gen i7 2.90 Ghz",
                "Apple M2",
                "Xeon W2123 3.60Ghz",
                "Intel Xeon W-2123",
                "08 Gen i5 2.90 Ghz",
                "12 Gen i5",
                "11 Gen i3",
                "NA"
              ], (val) => cpu = val),

              buildDropdown("RAM", ram, [
                "128 GB",
                "64 GB",
                "32 GB",
                "24 GB",
                "16 GB",
                "8 GB",
                "NA"
              ], (val) => ram = val),

              buildDropdown("GPU", gpu, [
                "4 GB Nvidia GT 730",
                "4 GB Nvidia T400",
                "6 GB Nvidia GTX 1660",
                "8 GB Nvidia RTX 3050",
                "4 GB Nvidia RTX 1050 super",
                "Intel Iris Graphics",
                "Intel Iris Graphics Plus",
                "N/A"
              ], (val) => gpu = val),

              buildDropdown("Storage", storage,
                  ["2 TB", "1 TB", "500 GB", "256 GB","NA"],
                  (val) => storage = val),

              buildDropdown("Keyboard", keyboard,
                  ["Dell", "Logitech", "HP", "Sony", "NA"],
                  (val) => keyboard = val),

              buildDropdown("Mouse", mouse,
                  ["Dell", "Logitech", "HP", "Sony", "NA"],
                  (val) => mouse = val),

              buildDropdown("Monitor", monitor,
                  ["Dell", "Logitech", "HP", "Sony", "NA"],
                  (val) => monitor = val),

              buildDropdown("Headphones", headphones,
                  ["Dell", "Logitech", "HP", "Sony", "NA"],
                  (val) => headphones = val),

              buildField("Operating System",
                  TextEditingController(text: os)),

              buildDropdown("Status", statusValue, [
                "Appointed",
                "Assign",
                "No User",
                "No System"
              ], (val) => statusValue = val),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent),
            onPressed: () async {

              await FirebaseFirestore.instance
                  .collection(collectionName)
                  .doc(seatId)
                  .set({
                "empId": empId.text.trim(),
                "empName": empName.text.trim(),
                "role": role.text.trim(),
                "status": statusValue,
                "systemConfig": {
                  "cpu": cpu,
                  "ram": ram,
                  "gpu": gpu,
                  "storage": storage,
                  "keyboard": keyboard,
                  "mouse": mouse,
                  "monitor": monitor,
                  "headphones": headphones,
                  "os": os,
                }
              });

              Navigator.pop(context);
            },
            child: const Text("Save",
                style: TextStyle(color: Colors.black)),
          )
        ],
      ),
    );
  }

  Widget buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white24)),
          focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.orangeAccent)),
        ),
      ),
    );
  }

  Widget buildDropdown(String label, String value,
      List<String> options, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        value: value,
        dropdownColor: Colors.black,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white24)),
          focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.orangeAccent)),
        ),
        items: options
            .map((e) =>
                DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (val) {
          if (val != null) onChanged(val);
        },
      ),
    );
  }

  Color getColor(String seatId) {
    String status = seatStatus[seatId] ?? "No System";

    switch (status) {
      case "Appointed":
        return Colors.greenAccent;
      case "Assign":
        return Colors.yellowAccent;
      case "No User":
        return Colors.redAccent;
      default:
        return Colors.grey.shade700;
    }
  }

  Widget buildChair(String seatId) {
    return InkWell(
      onTap: () => openSeat(seatId),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          Color baseColor = getColor(seatId);

          return Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: baseColor,
                      blurRadius: 5 + (_controller.value * 8),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child:
                    const Icon(Icons.chair_alt, color: Colors.black),
              ),
              const SizedBox(height: 5),
              Text(seatId,
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold))
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Training Division"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Text("Training Room",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold)),

            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: seatIds
                  .map((id) => Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 15),
                        child: buildChair(id),
                      ))
                  .toList(),
            ),

            const SizedBox(height: 40),

            Container(
              width: 550,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade900,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text("Training Table",
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}