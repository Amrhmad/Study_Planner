import 'package:flutter/material.dart';

import 'app_state.dart';

// استيراد الشاشات
import 'screens/home_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/add_task_screen.dart';
import 'screens/exams_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/profile_screen.dart';

// نقطة بداية التطبيق
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // استرجاع اسم المستخدم المحفوظ
  await StudyPlannerState.instance.loadSavedUser();

  runApp(const StudyPlannerApp());
}

// الألوان الأساسية
class AppColors {
  static const purple = Color(0xFF6C63FF);
  static const lightPurple = Color(0xFFEDEBFF);
  static const background = Color(0xFFFFFFFF);
  static const text = Color(0xFF25243A);
  static const muted = Color(0xFF77788A);
  static const border = Color(0xFFE5E7EB);
}

// التطبيق الرئيسي
class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('en'),
      supportedLocales: const [Locale('en')],
      title: 'Study Planner',
      debugShowCheckedModeBanner: false,

      // التصميم العام
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.purple,
          primary: AppColors.purple,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.purple,
              width: 1.5,
            ),
          ),
        ),
      ),

      // شاشة تسجيل الدخول
      initialRoute: LoginScreen.routeName,

      // مسارات التنقل
      routes: {
        HomeScreen.routeName: (_) => const HomeScreen(),
        TasksScreen.routeName: (_) => const TasksScreen(),
        AddTaskScreen.routeName: (_) => const AddTaskScreen(),
        ExamsScreen.routeName: (_) => const ExamsScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        SignupScreen.routeName: (_) => const SignupScreen(),

        // صفحة الملف الشخصي
        ProfileScreen.routeName: (_) => const ProfileScreen(),
      },
    );
  }
}
