import 'package:flutter/material.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xff111827),
        border: Border(
          bottom: BorderSide(
            color: Color(0xff374151),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          const Text(
            "Rug CNC Studio",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(width: 40),

          _menu("File"),
          _menu("Edit"),
          _menu("View"),
          _menu("Image"),
          _menu("Machine"),
          _menu("Help"),

          const Spacer(),

          const Icon(Icons.wifi_off, color: Colors.red),

          const SizedBox(width: 8),

          const Text("Machine Offline"),

          const SizedBox(width: 25),

          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xff2563EB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _menu(String title) {
    return Padding(
      padding: const EdgeInsets.only(right: 22),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.white70,
          ),
        ),
      ),
    );
  }
}