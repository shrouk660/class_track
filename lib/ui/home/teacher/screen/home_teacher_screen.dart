import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';

import '../tabs/history_teacher_tab.dart';
import '../tabs/home_teacher_tab.dart';
import '../tabs/profile_teacher_tab.dart';


class HomeTeacherScreen extends StatefulWidget {
  const HomeTeacherScreen({super.key});

  @override
  State<HomeTeacherScreen> createState() => _HomeStudentScreenState();
}

class _HomeStudentScreenState extends State<HomeTeacherScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _tabs = [
    TeacherHomeTab(),
    TeacherHistoryTab(),
    TeacherProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_selectedIndex],
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ColorsManager.Line)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: StringsManager.tabHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history_rounded),
              selectedIcon: const Icon(Icons.history_rounded),
              label: StringsManager.tabHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: StringsManager.tabProfile,
            ),
          ],
        ),
      ),
    );
  }
}
