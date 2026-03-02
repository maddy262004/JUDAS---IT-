import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EstimationRoomPage extends StatefulWidget {
  const EstimationRoomPage({super.key});

  @override
  State<EstimationRoomPage> createState() => _EstimationRoomPageState();
}

class _EstimationRoomPageState extends State<EstimationRoomPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final String collectionName = "estimation_room";

  Map<String, String> bayStatus = {};

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    FirebaseFirestore.instance.collection(collectionName).snapshots().listen((
      snapshot,
    ) {
      for (var doc in snapshot.docs) {
        bayStatus[doc.id] = doc['status'] ?? "No System";
      }
      setState(() {});
    });
  }

  // ================= OPEN BAY =================
  void openBay(String bayId) async {
    final docRef = FirebaseFirestore.instance
        .collection(collectionName)
        .doc(bayId);

    final doc = await docRef.get();

    if (!doc.exists) {
      showBayForm(bayId, null);
    } else {
      showBayDetails(bayId, doc.data()!);
    }
  }

  // ================= VIEW MODE =================
  void showBayDetails(String bayId, Map<String, dynamic> data) {
    Map config = data["systemConfig"] ?? {};

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: Colors.black,
            title: Text(
              bayId,
              style: const TextStyle(color: Colors.orangeAccent),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  buildDetail("Host Name", data["empId"]),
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
                      backgroundColor: Colors.orangeAccent,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      showBayForm(bayId, data);
                    },
                    icon: const Icon(Icons.edit, color: Colors.black),
                    label: const Text(
                      "Edit",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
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
      subtitle: Text(label, style: const TextStyle(color: Colors.white54)),
    );
  }

  // ================= FORM =================
  void showBayForm(String bayId, Map<String, dynamic>? data) {
    final empId = TextEditingController(text: data?["empId"] ?? "");
    final empName = TextEditingController(text: data?["empName"] ?? "");
    final role = TextEditingController(text: data?["role"] ?? "");
    final osController = TextEditingController(
      text: data?["systemConfig"]?["os"] ?? "",
    );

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
      builder:
          (_) => AlertDialog(
            backgroundColor: Colors.black,
            title: Text(
              bayId,
              style: const TextStyle(color: Colors.orangeAccent),
            ),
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
                  buildDropdown(
                    "Storage",
                    storage,
                    storageOptions,
                    (v) => storage = v,
                  ),
                  buildDropdown(
                    "Keyboard",
                    keyboard,
                    brandOptions,
                    (v) => keyboard = v,
                  ),
                  buildDropdown("Mouse", mouse, brandOptions, (v) => mouse = v),
                  buildDropdown(
                    "Monitor",
                    monitor,
                    brandOptions,
                    (v) => monitor = v,
                  ),
                  buildDropdown(
                    "Headphones",
                    headphones,
                    brandOptions,
                    (v) => headphones = v,
                  ),

                  buildField("Operating System", osController),

                  buildDropdown(
                    "Status",
                    statusValue,
                    statusOptions,
                    (v) => statusValue = v,
                  ),
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                ),
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection(collectionName)
                      .doc(bayId)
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
                        },
                      });

                  Navigator.pop(context);
                },
                child: const Text(
                  "Save",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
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
    "10 Gen i3",
  ];

  final ramOptions = ["128 GB", "64 GB", "32 GB", "24 GB", "16 GB", "8 GB"];

  final gpuOptions = [
    "4 GB Nvidia GT 730",
    "4 GB Nvidia T400",
    "6 GB Nvidia GTX 1660",
    "8 GB Nvidia RTX 3050",
    "4 GB Nvidia RTX 1050 super",
    "Intel Iris Graphics",
    "Intel Iris Graphics Plus",
    "4 GB Nvidia GT 610",
    "N/A",
  ];

  final storageOptions = ["2 TB", "1 TB", "500 GB", "256 GB"];
  final brandOptions = ["Dell", "Logitech", "HP", "Sony", "Desibel","Samsung","NA","Red Gear","Portronics","lenovo",];
  final statusOptions = ["Appointed", "Assign", "No User", "No System"];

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
            borderSide: BorderSide(color: Colors.white24),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.orangeAccent),
          ),
        ),
      ),
    );
  }

  Widget buildDropdown(
    String label,
    String value,
    List<String> options,
    Function(String) onChanged,
  ) {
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
            borderSide: BorderSide(color: Colors.white24),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.orangeAccent),
          ),
        ),
        items:
            options
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
        onChanged: (val) {
          if (val != null) onChanged(val);
        },
      ),
    );
  }

  Color getColor(String bayId) {
    String status = bayStatus[bayId] ?? "No System";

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

  Widget buildBay(String bayId) {
    return InkWell(
      onTap: () => openBay(bayId),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          Color baseColor = getColor(bayId);

          return Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: baseColor,
                      blurRadius: 5 + (_controller.value * 8),
                    ),
                  ],
                ),
                child: const Icon(Icons.chair_alt, color: Colors.black),
              ),
              const SizedBox(height: 5),
              Text(
                bayId,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Estimation Room"),
        centerTitle: true,
      ),
      body: Center(
        child: SizedBox(
          width: 900,
          height: 600,
          child: Stack(
            children: [
              Positioned(top: 80, left: 150, child: buildBay("CAB027")),
              Positioned(top: 80, left: 400, child: buildBay("CAB028")),
              Positioned(top: 80, left: 650, child: buildBay("CAB029")),

              Positioned(
                top: 170,
                left: 130,
                child: Container(
                  width: 600,
                  height: 70,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.shade900,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    "Estimation Room",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              Positioned(top: 250, left: 150, child: buildBay("CAB024")),
              Positioned(top: 250, left: 400, child: buildBay("CAB025")),
              Positioned(top: 250, left: 650, child: buildBay("CAB026")),

              Positioned(top: 420, left: 400, child: buildBay("CAB023")),
            ],
          ),
        ),
      ),
    );
  }
}
