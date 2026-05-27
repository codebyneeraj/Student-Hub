import 'package:flutter/material.dart';
import 'core/widgets/bottom_nav_bar.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/grades/grades_screen.dart';
import 'features/schedule/schedule_screen.dart';
import 'features/notes/notes_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const DashboardScreen(),
          GradesScreen(isActive: _selectedIndex == 1),
          const ScheduleScreen(),
          const NotesScreen(),
        ],
      ),
      bottomNavigationBar: StudentHubBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
