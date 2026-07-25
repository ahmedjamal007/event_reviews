import 'package:flutter/material.dart';

import '../theme.dart';
import 'dashboard_screen.dart';
import 'events_list_screen.dart';
import 'settings_screen.dart';

/// The signed-in shell: three bottom tabs. The Events tab hosts its own
/// Navigator so the list -> form -> tickets stack stays inside the tab.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // Titles for the tabs that use the shared AppBar (Events has its own).
    const titles = ['الرئيسية', '', 'الإعدادات'];
    final body = IndexedStack(
      index: _index,
      children: [
        const DashboardScreen(),
        Navigator(
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (_) => const EventsListScreen(),
          ),
        ),
        const SettingsScreen(),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.bg,
      // The Events tab renders its own Scaffold/AppBar via its Navigator.
      appBar: _index == 1
          ? null
          : AppBar(title: Text(titles[_index])),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: AppColors.brand,
        unselectedItemColor: AppColors.muted,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Text('▦', style: TextStyle(fontSize: 18)),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Text('★', style: TextStyle(fontSize: 18)),
            label: 'الفعاليات',
          ),
          BottomNavigationBarItem(
            icon: Text('⚙', style: TextStyle(fontSize: 18)),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}
