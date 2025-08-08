// lib/screens/main_page.dart

import 'package:flutter/material.dart';
import 'package:hemoku/screens/edukasi_screen.dart'; // <-- Pastikan impor ini ada
import 'package:hemoku/screens/home_screen.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/screens/imt_screen.dart';
import 'package:hemoku/screens/alarm_screen.dart';
import 'package:hemoku/screens/motivation_feed_screen.dart';

// Ganti nama state agar bisa diakses oleh GlobalKey
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => MainPageState();
}

class MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  void changeTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // --- PERBAIKAN DI DAFTAR INI ---
  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    EdukasiScreen(), // <-- GANTI placeholder dengan ini
    IMTScreen(),
    AlarmScreen(),
    MotivationFeedScreen(),
  ];
  // ------------------------------

  void _onItemTapped(int index) {
    changeTab(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Edukasi'),
          BottomNavigationBarItem(icon: Icon(Icons.monitor_weight), label: 'IMT'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alarm'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Untukmu'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: AppColors.primaryRed,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}