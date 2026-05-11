import 'package:bottom_nav_layout/bottom_nav_layout.dart';
import 'package:flutter/material.dart';
import 'package:userr_app/doctorall.dart';
import 'package:userr_app/home.dart';
import 'package:userr_app/my_cart.dart'; // Ensure this is the correct import for MyCart
import 'package:userr_app/myappoinment.dart';
import 'package:userr_app/myprofile.dart';
import 'package:userr_app/productall.dart';
import 'package:userr_app/user_homepage.dart';

class IndexPage extends StatelessWidget {
  const IndexPage({super.key});

  final Color bg = const Color(0xFF0B0B0B);
  final Color orange = const Color(0xFFFF6A00);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        scaffoldBackgroundColor: bg,
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: const Color(0xFF171717),
          selectedItemColor: orange,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
        ),
      ),
      child: BottomNavLayout(
        // FIX: Added the 6th page (MyCart) to match the 6th nav item
        pages: [
          (_) => const UserHomePage(),
          (_) => const Productdetail(),
          (_) => const Doctorpage(),
          (_) => const Myappoinment(),
          (_) => const Myprofile(),
          (_) => const MyCart(), // Added this
        ],

        bottomNavigationBar: (currentIndex, onTap) {
          return BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) => onTap(index),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: orange,
            unselectedItemColor: Colors.grey,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart),
                label: "Products",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.medical_services),
                label: "Doctors",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month),
                label: "My Appoinment",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: "Profile",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_bag),
                label: "Cart",
              ),
            ],
          );
        },
        savePageState: true,
        lazyLoadPages: true,
        pageStack: ReorderToFrontPageStack(initialPage: 0),
      ),
    );
  }
}
