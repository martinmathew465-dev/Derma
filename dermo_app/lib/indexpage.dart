import 'package:bottom_nav_layout/bottom_nav_layout.dart';

import 'package:flutter/material.dart';
import 'package:user_app/appoinment.dart';
import 'package:user_app/home.dart';

class IndexPage extends StatelessWidget {
  const IndexPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomNavLayout(
      pages: [
        (_) => const Home(),

        /// ✅ FIX: Pass required dermatologistId
        (_) => const MyAppointments(),
      ],

      bottomNavigationBar: (currentIndex, onTap) {
        return BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) => onTap(index),

          type: BottomNavigationBarType.fixed,

          backgroundColor: const Color(0xFF171717),

          selectedItemColor: const Color(0xFFFF6A00),

          unselectedItemColor: Colors.grey,

          elevation: 10,

          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),

          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),

            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month),
              label: "Appointment",
            ),
          ],
        );
      },

      savePageState: true,
      lazyLoadPages: true,

      pageStack: ReorderToFrontPageStack(initialPage: 0),
    );
  }
}
