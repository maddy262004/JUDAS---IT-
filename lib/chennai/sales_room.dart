import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SalesRoomPage extends StatefulWidget {
  const SalesRoomPage({super.key});

  @override
  State<SalesRoomPage> createState() => _SalesRoomPageState();
}

class _SalesRoomPageState extends State<SalesRoomPage>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  final String collectionName = "sales_room";

  Map<String, String> seatStatus = {};

  final List<String> seatIds = [
    "SAL018",
    "SAL019",
    "SAL020",
    "SAL021",
    "SAL022",
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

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

  // ================= OPEN SEAT =================
  void openSeat(String seatId) async {
    final doc = await FirebaseFirestore.instance
        .collection(collectionName)
        .doc(seatId)
        .get();

    if (!doc.exists) {
      showSeatForm(seatId, null);
    } else {
      showSeatDetails(seatId, doc.data()!);
    }
  }

  // ================= VIEW MODE =================
  void showSeatDetails(String seatId, Map<String, dynamic> data) {
    Map config = data["systemConfig"] ?? {};

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text(seatId,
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

  // ================= FORM =================
  void showSeatForm(String seatId, Map<String, dynamic>? data) {

    final empId = TextEditingController(text: data?["empId"] ?? "");
    final empName = TextEditingController(text: data?["empName"] ?? "");
    final role = TextEditingController(text: data?["role"] ?? "");
    final osController =
        TextEditingController(text: data?["systemConfig"]?["os"] ?? "");

    Map config = data?["systemConfig"] ?? {};

    String cpu = config["cpu"] ?? "12 Gen i7 2.10 Ghz";
    String ram = config["ram"] ?? "16 GB";
    String gpu = config["gpu"] ?? "4 GB Nvidia GT 730";
    String storage = config["storage"] ?? "500 GB";
    String keyboard = config["keyboard"] ?? "Dell";
    String mouse = config["mouse"] ?? "Dell";
    String monitor = config["monitor"] ?? "Dell";
    String headphones = config["headphones"] ?? "NA";
    String statusValue = data?["status"] ?? "No System";

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text(seatId,
            style: const TextStyle(color: Colors.orangeAccent)),
        content: SingleChildScrollView(
          child: Column(
            children: [

              buildField("Employee ID", empId),
              buildField("Employee Name", empName),
              buildField("Role", role),

              const Divider(color: Colors.white24),

              buildDropdown("CPU", cpu, cpuOptions, (v) => cpu = v),
              buildDropdown("RAM", ram, ramOptions, (v) => ram = v),
              buildDropdown("GPU", gpu, gpuOptions, (v) => gpu = v),
              buildDropdown("Storage", storage, storageOptions, (v) => storage = v),
              buildDropdown("Keyboard", keyboard, brandOptions, (v) => keyboard = v),
              buildDropdown("Mouse", mouse, brandOptions, (v) => mouse = v),
              buildDropdown("Monitor", monitor, brandOptions, (v) => monitor = v),
              buildDropdown("Headphones", headphones, brandOptions, (v) => headphones = v),

              buildField("Operating System", osController),

              buildDropdown("Status", statusValue, statusOptions,
                  (v) => statusValue = v),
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
                  "os": osController.text.trim(),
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

  // ================= UI COMPONENTS =================

  Widget buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
      padding: const EdgeInsets.only(bottom: 12),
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

  Widget buildSeat(String seatId) {
    return InkWell(
      onTap: () => openSeat(seatId),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          Color baseColor = getColor(seatId);

          return Column(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: baseColor,
                      blurRadius: 5 + (_controller.value * 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.chair_alt,
                  color: Colors.black,
                  size: 32,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                seatId,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= OPTIONS =================

  final cpuOptions = [
    "14 Gen i7 2.10Ghz",
    "12 Gen i7 2.10 Ghz",
    "10 Gen i7 2.90 Ghz",
    "Apple M2",
    "Xeon W2123 3.60Ghz",
    "Intel Xeon W-2123",
    "08 Gen i5 2.90 Ghz",
    "12 Gen i5",
    "11 Gen i3",
  ];

  final ramOptions = ["128 GB","64 GB","32 GB","24 GB","16 GB","8 GB"];
  final gpuOptions = [
    "4 GB Nvidia GT 730",
    "4 GB Nvidia T400",
    "6 GB Nvidia GTX 1660",
    "8 GB Nvidia RTX 3050",
    "4 GB Nvidia RTX 1050 super",
    "Intel Iris Graphics",
    "Intel Iris Graphics Plus",
    "N/A"
  ];
  final storageOptions = ["2 TB","1 TB","500 GB","256 GB"];
  final brandOptions = ["Dell","Logitech","HP","Sony","NA"];
  final statusOptions = ["Appointed","Assign","No User","No System"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Sales Room"),
        centerTitle: true,
      ),
      body: Center(
        child: SizedBox(
          width: 900,
          height: 600,
          child: Stack(
            children: [

              Positioned(top: 60, left: 400, child: buildSeat("SAL022")),

              Positioned(top: 200, left: 150, child: buildSeat("SAL021")),
              Positioned(top: 350, left: 150, child: buildSeat("SAL020")),

              Positioned(top: 200, left: 650, child: buildSeat("SAL019")),
              Positioned(top: 350, left: 650, child: buildSeat("SAL018")),

              Positioned(
                top: 220,
                left: 330,
                child: Container(
                  width: 250,
                  height: 200,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade900,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const RotatedBox(
                    quarterTurns: 1,
                    child: Text(
                      "BD Room",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}