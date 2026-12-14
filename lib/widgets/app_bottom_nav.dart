import 'package:flutter/material.dart';

class AppBottomNav extends StatelessWidget {
  final int selectedIndex;

  const AppBottomNav({
    super.key,
    required this.selectedIndex,
  });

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
    Icons.home_rounded,
    Icons.checklist_rounded,
    Icons.school_rounded,
    Icons.calendar_month_rounded,
  ];

  static const Color backgroundColor = Color(0xFF171B35);
  static const Color selectedColor = Color(0xFFA99AFF);
  static const Color inactiveColor = Color(0xFF9298B5);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: backgroundColor,
        border: Border(
          top: BorderSide(
            color: Color(0xFF303653),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: List.generate(
              _routes.length,
              (index) {
                final selected = selectedIndex == index;

                return Expanded(
                  child: InkWell(
                    onTap: () {
                      if (selected) return;

                      Navigator.pushReplacementNamed(
                        context,
                        _routes[index],
                      );
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 19,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? selectedColor.withValues(alpha: 0.16)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            _icons[index],
                            size: 23,
                            color: selected ? selectedColor : inactiveColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _labels[index],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                selected ? FontWeight.bold : FontWeight.w500,
                            color: selected ? selectedColor : inactiveColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
