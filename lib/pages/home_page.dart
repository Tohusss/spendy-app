import 'package:flutter/material.dart';
import 'home_content.dart';
import 'search_page.dart';
import 'add_page.dart';
import 'report_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  final pages = [
    HomeContent(),
    SearchPage(),
    AddPage(),
    ReportPage(),
    ProfilePage(),
  ];

  /// FIXED: Prevent Flutter from recoloring PNG icons
  Widget navIcon(String path) {
    return IconTheme(
      data: const IconThemeData(
        color: null, // VERY IMPORTANT: keeps original PNG colors
      ),
      child: Image.asset(
        path,
        width: 28,
        height: 28,
        fit: BoxFit.contain,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Spendy",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() => currentIndex = index);
        },
        height: 70,
        destinations: [
          NavigationDestination(
            icon: navIcon("assets/icons/records.png"),
            label: "Records",
          ),
          NavigationDestination(
            icon: navIcon("assets/icons/search.png"),
            label: "Search",
          ),
          NavigationDestination(
            icon: navIcon("assets/icons/add.png"),
            label: "Add",
          ),
          NavigationDestination(
            icon: navIcon("assets/icons/report.png"),
            label: "Report",
          ),
          NavigationDestination(
            icon: navIcon("assets/icons/profile.png"),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
