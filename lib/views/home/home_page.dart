// lib/views/home/home_page.dart
import 'package:flutter/material.dart';
import 'calendar_page.dart';
import 'pomodoro_page.dart';
import 'mood_page.dart';
import 'settings_page.dart';
import 'leaderboard_page.dart';
import 'stats_page.dart';
import 'ambiance_page.dart';
import '../motivation_page.dart';
  
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  // Liste des pages principales
  final List<Widget> pages = const [
    CalendarPage(),
    PomodoroPage(),
    MoodPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.pink[400],
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        elevation: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Calendrier",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.timer),
            label: "Pomodoro",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mood),
            label: "Humeur",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Paramètres",
          ),
        ],
      ),

      floatingActionButton: _buildQuickAccessMenu(),
    );
  }

  /// Menu flottant pour accès rapide aux pages secondaires
  Widget _buildQuickAccessMenu() {
    return PopupMenuButton(
      offset: const Offset(0, -10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

      icon: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.pink.shade300, Colors.purple.shade300]),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withAlpha(102),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
           
      itemBuilder: (context) => [
        //popup menu items hia tab3ath beha lel page eli 7ab na3mlha navigation
        PopupMenuItem(
          onTap: () => _navigate(() => const LeaderboardPage()),
          child: const ListTile(
            leading: Icon(Icons.leaderboard, color: Colors.amber),
            title: Text("Classement"),
            dense: true,
          ),
        ),
        PopupMenuItem(
          onTap: () => _navigate(() => const StatsPage()),
          child: const ListTile(
            leading: Icon(Icons.bar_chart, color: Colors.blue),
            title: Text("Statistiques"),
            dense: true,
          ),
        ),
        PopupMenuItem(
          onTap: () => _navigate(() => const AmbiancePage()),
          child: const ListTile(
            leading: Icon(Icons.music_note, color: Colors.purple),
            title: Text("Ambiance sonore"),
            dense: true,
          ),
        ),
        PopupMenuItem(
          onTap: () => _navigate(() => const MotivationPage()),
          child: const ListTile(
            leading: Icon(Icons.lightbulb, color: Colors.orange),
            title: Text("Citations motivantes"),
            dense: true,
          ),
        ),
      ],
    );
  }

  /// Navigation avec délai pour éviter bug de PopupMenu
  void _navigate(Widget Function() builder) {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (context) => builder()));
    });
  }
}
