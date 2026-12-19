import 'package:class_track/core/resources/colors_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../tabs/history_tab/history_teacher_tab.dart';
import '../tabs/home_tab/screens/home_teacher_tab.dart';
import '../tabs/profile_tab/profile_teacher_tab.dart';

class HomeTeacherScreen extends StatefulWidget {
  const HomeTeacherScreen({super.key});

  @override
  State<HomeTeacherScreen> createState() => _HomeTeacherScreenState();
}

class _HomeTeacherScreenState extends State<HomeTeacherScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _tabs = [
    TeacherHomeTab(),
    TeacherHistoryTab(),
    TeacherProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    context.locale;
    return Scaffold(
      backgroundColor: ColorsManager.teacherBackground,
      body: _tabs[_selectedIndex],
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ColorsManager.Line)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: ColorsManager.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            height: 70.h,
            indicatorColor: Colors.transparent,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(
                size: 22.r,
                color: selected
                    ? ColorsManager.primaryColor
                    : ColorsManager.mutedLight,
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 12.sp,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? ColorsManager.primaryColor
                    : ColorsManager.mutedLight,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (i) => setState(() => _selectedIndex = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_outlined),
                label: StringsManager.tabHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.history_outlined),
                selectedIcon: const Icon(Icons.history_outlined),
                label: StringsManager.tabHistory,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_outline_rounded),
                label: StringsManager.tabProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
