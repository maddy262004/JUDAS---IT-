import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductionFloorPage2 extends StatefulWidget {
  const ProductionFloorPage2({super.key});

  @override
  State<ProductionFloorPage2> createState() => _ProductionFloorPage2State();
}

class _ProductionFloorPage2State extends State<ProductionFloorPage2>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final String collectionName = "production_floor";

  Map<String, String> seatStatus = {};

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
        seatStatus[doc.id] = doc['status'] ?? "No System";
      }
      setState(() {});
    });
  }

  // ================= SEAT CLICK =================
  void openSeat(String seatId) async {
    final doc =
        await FirebaseFirestore.instance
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
      builder:
          (_) => AlertDialog(
            backgroundColor: Colors.black,
            title: Text(
              seatId,
              style: const TextStyle(color: Colors.orangeAccent),
            ),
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
                      backgroundColor: Colors.orangeAccent,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      showSeatForm(seatId, data);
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
  void showSeatForm(String seatId, Map<String, dynamic>? data) {
    final empId = TextEditingController(text: data?["empId"] ?? "");
    final empName = TextEditingController(text: data?["empName"] ?? "");
    final role = TextEditingController(text: data?["role"] ?? "");
    final osController = TextEditingController(
      text: data?["systemConfig"]?["os"] ?? "",
    );

    Map config = data?["systemConfig"] ?? {};

    String cpu = config["cpu"] ?? cpuOptions.first;
    String ram = config["ram"] ?? ramOptions.first;
    String gpu = config["gpu"] ?? gpuOptions.first;
    String storage = config["storage"] ?? storageOptions.first;
    String keyboard = config["keyboard"] ?? brandOptions.first;
    String mouse = config["mouse"] ?? brandOptions.first;
    String monitor = config["monitor"] ?? brandOptions.first;
    String headphones = config["headphones"] ?? "NA";
    String statusValue = data?["status"] ?? "No System";

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: Colors.black,
            title: Text(
              seatId,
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
    "not Assign",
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
    "N/A",
  ];
  final storageOptions = ["2 TB", "1 TB", "500 GB", "256 GB"];
  final brandOptions = ["Dell", "Logitech", "HP", "Sony", "NA"];
  final statusOptions = ["Appointed", "Assign", "No User", "No System"];

  Widget buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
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
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        dropdownColor: Colors.black,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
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
                width: 60,
                height: 60,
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
                child: const Icon(Icons.chair_alt, color: Colors.black),
              ),
              const SizedBox(height: 5),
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

  // ================= FULL BAY =================
  Widget buildFullBay(List<String> topSeats, List<String> bottomSeats) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children:
              topSeats
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.all(8),
                      child: buildSeat(e),
                    ),
                  )
                  .toList(),
        ),
        Container(
          width: 400,
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.blueGrey.shade900,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children:
              bottomSeats
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.all(8),
                      child: buildSeat(e),
                    ),
                  )
                  .toList(),
        ),
      ],
    );
  }

  // ================= HALF BAY =================
  Widget buildHalfBay(List<String> seats) {
    return Column(
      children: [
        Container(
          width: 400,
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.blueGrey.shade900,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children:
              seats
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.all(8),
                      child: buildSeat(e),
                    ),
                  )
                  .toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Production Floor"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),

            buildFullBay(
              ["CAB001", "CAB002", "CAB003", "CAB004", "CAB005"],
              ["CAB016", "CAB017", "CAB018", "CAB019", "CAB020"],
            ),

            const SizedBox(height: 90),

            buildFullBay(
              ["CAB021", "CAB022", "CAB023", "CAB024", "CAB025"],
              ["CAB036", "CAB037", "CAB038", "CAB039", "CAB040"],
            ),

            const SizedBox(height: 90),

            buildHalfBay(["CAB041", "CAB042", "CAB043", "CAB044", "CAB045"]),

            const SizedBox(height: 90),

            buildFullBay(
              ["CAB056", "CAB057", "CAB058", "CAB059", "CAB060"],
              ["CAB061", "CAB062", "CAB063", "CAB064", "CAB065"],
            ),

            const SizedBox(height: 90),

            buildFullBay(
              ["CAB076", "CAB077", "CAB078", "CAB079", "CAB080"],
              ["CAB081", "CAB082", "CAB083", "CAB084", "CAB085"],
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
