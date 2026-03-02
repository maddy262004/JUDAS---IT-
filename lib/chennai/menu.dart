import 'package:flutter/material.dart';
import 'package:judas/chennai/dev_room.dart';
import 'package:judas/chennai/estimation_room.dart';
import 'package:judas/chennai/hallway1.dart';
import 'package:judas/chennai/hallway2.dart';
import 'package:judas/chennai/hr_room.dart';
import 'package:judas/chennai/sales_room.dart';
import 'package:judas/chennai/seating_matrix.dart';

class RoomMenuScreen_Chennai extends StatelessWidget {
  const RoomMenuScreen_Chennai({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> rooms = [
      {
        "title": "Training Room",
        "icon": Icons.school,
        "page": const TrainingDivisionPage(),
      },
      {
        "title": "Estimation Room",
        "icon": Icons.calculate,
        "page": const EstimationRoomPage(), // Replace later
      },
      {
        "title": "Developer Room",
        "icon": Icons.code,
        "page": const DeveloperRoomPage(),
      },
      {
        "title": "HR Room",
        "icon": Icons.people,
        "page": const HrRoomPage(),
      },
      {
        "title": "Hallway 1",
        "icon": Icons.meeting_room,
        "page": const ProductionFloorPage(),
      },
      {
        "title": "Hallway 2",
        "icon": Icons.apartment,
        "page": const ProductionFloorPage2(),
      },
      {
        "title": "Sales Room",
        "icon": Icons.call_to_action,
        "page": const SalesRoomPage(),
      },
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Select Room",style: TextStyle(color: Colors.white),),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: GridView.builder(
          itemCount: rooms.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7, // 3 cards per row (perfect for web)
            crossAxisSpacing: 25,
            mainAxisSpacing: 25,
            childAspectRatio: 1.2,
          ),
          itemBuilder: (context, index) {
            final room = rooms[index];

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => room["page"]),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blueGrey.shade800,
                      Colors.deepPurple.shade800,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      room["icon"],
                      size: 55,
                      color: Colors.orangeAccent,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      room["title"],
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}