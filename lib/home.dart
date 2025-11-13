import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'homies.dart';
import 'diary.dart';
import 'weather.dart';
import 'todolist.dart';
import 'login.dart'; // make sure this file exists

const LinearGradient appGradient = LinearGradient(
  colors: [Color(0xFF4F7E6A), Color(0xFF2F5C4B)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  static const String id = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const List<String> _labels = [
    'Home',
    'Diary',
    'Weather',
    'To Do List',
  ];

  static const List<IconData> _icons = [
    Icons.home,
    Icons.book,
    Icons.cloud,
    Icons.checklist,
  ];

  static final List<Widget> _pages = [
    const NewsFeedPage(),
    const DiaryPage(),
    const WeatherPage(),
    const ToDoListPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // 🔒 Logout Function
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login'); // or LoginScreen.id
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: appGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Container(
            decoration: const BoxDecoration(gradient: appGradient),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(_labels[_selectedIndex]),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  tooltip: 'Logout',
                  onPressed: _logout,
                ),
              ],
            ),
          ),
        ),
        body: _pages[_selectedIndex],
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(gradient: appGradient),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            backgroundColor: Colors.transparent,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            items: List.generate(
              _labels.length,
              (index) => BottomNavigationBarItem(
                icon: Icon(_icons[index]),
                label: _labels[index],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
