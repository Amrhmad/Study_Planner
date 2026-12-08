import 'package:flutter/material.dart';
import '../main.dart';

class AppBottomNav extends StatelessWidget {
  final int selectedIndex;

  const AppBottomNav({super.key, required this.selectedIndex});

  static const _routes = [
    '/home',
    '/tasks',
    '/exams',
    '/schedule',
  ];

  static const _labels = [
    'Home',
    'Tasks',
    'Exams',
    'Schedule',
  ];

  static const _icons = [
    Icons.home_outlined,
    Icons.checklist_outlined,
    Icons.school_outlined,
    Icons.calendar_month_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      indicatorColor: AppColors.lightPurple,
      onDestinationSelected: (index) {
        if (index == selectedIndex) return;

        Navigator.pushReplacementNamed(context, _routes[index]);
      },
      destinations: List.generate(
        _labels.length,
        (index) => NavigationDestination(
          icon: Icon(_icons[index]),
          label: _labels[index],
        ),
      ),
    );
  }
}
