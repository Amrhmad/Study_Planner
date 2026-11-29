
import 'package:flutter/material.dart'; // استيراد مكتبة Flutter لبناء واجهة التطبيق

// استيراد الشاشات التي يستخدمها التطبيق
import 'screens/home_screen.dart'; // استيراد الشاشة الرئيسية
import 'screens/tasks_screen.dart'; // استيراد شاشة المهام
import 'screens/add_task_screen.dart'; // استيراد شاشة إضافة مهمة
import 'screens/exams_screen.dart'; // استيراد شاشة الاختبارات
import 'screens/login_screen.dart'; // استيراد شاشة تسجيل الدخول
import 'screens/signup_screen.dart'; // استيراد شاشة إنشاء حساب جديد

// نقطة البداية التي يبدأ منها تشغيل التطبيق
void main() {
  // تشغيل التطبيق باستخدام الكلاس الرئيسي
  runApp(const StudyPlannerApp());
}

// الألوان الأساسية المشتركة بين كل واجهات التطبيق.
class AppColors {
  // اللون البنفسجي الأساسي المستخدم في الأزرار والعناصر
  static const purple = Color(0xFF6C63FF);

  // اللون البنفسجي الفاتح المستخدم في الخلفيات
  static const lightPurple = Color(0xFFEDEBFF);

  // اللون الأبيض المستخدم كخلفية أساسية
  static const background = Color(0xFFFFFFFF);

  // اللون الأساسي للنصوص
  static const text = Color(0xFF25243A);

  // لون النصوص الثانوية
  static const muted = Color(0xFF77788A);

  // لون حدود الحقول والعناصر
  static const border = Color(0xFFE5E7EB);
}

// نقطة تشغيل التطبيق وإعداد الألوان ومسارات التنقل.
class StudyPlannerApp extends StatelessWidget {
  // المُنشئ الخاص بالتطبيق
  const StudyPlannerApp({super.key});

  // بناء واجهة التطبيق وإعداداته الرئيسية
  @override
  Widget build(BuildContext context) {
    // إنشاء التطبيق وضبط اللغة والعنوان والتصميم والتنقل
    return MaterialApp(
      // تحديد اللغة الإنجليزية كلغة للتطبيق
      locale: const Locale('en'),

      // تحديد اللغات المدعومة في التطبيق
      supportedLocales: const [Locale('en')],

      // اسم التطبيق
      title: 'Study Planner',

      // إخفاء شريط وضع التصحيح من واجهة التطبيق
      debugShowCheckedModeBanner: false,

      // إعداد التصميم العام للتطبيق
      theme: ThemeData(
        // استخدام نظام تصميم Material 3
        useMaterial3: true,

        // تحديد لون خلفية الشاشات
        scaffoldBackgroundColor: AppColors.background,

        // إعداد ألوان التطبيق انطلاقًا من اللون البنفسجي
        colorScheme: ColorScheme.fromSeed(
          // اللون الأساسي الذي تُشتق منه الألوان
          seedColor: AppColors.purple,

          // تحديد اللون الأساسي للتطبيق
          primary: AppColors.purple,
        ),

        // إعداد الشكل العام لشريط العنوان في الشاشات
        appBarTheme: const AppBarTheme(
          // لون خلفية شريط العنوان
          backgroundColor: AppColors.background,

          // لون النصوص والأيقونات في شريط العنوان
          foregroundColor: AppColors.text,

          // إزالة الظل من شريط العنوان
          elevation: 0,

          // محاذاة عنوان شريط التطبيق إلى اليسار
          centerTitle: false,
        ),

        // إعداد الشكل الافتراضي لحقول الإدخال
        inputDecorationTheme: InputDecorationTheme(
          // تفعيل خلفية حقول الإدخال
          filled: true,

          // تحديد لون خلفية الحقول
          fillColor: Colors.white,

          // تحديد شكل الحدود الافتراضية للحقل
          border: OutlineInputBorder(
            // جعل زوايا الحقل دائرية
            borderRadius: BorderRadius.circular(12),

            // تحديد لون الحدود
            borderSide: const BorderSide(color: AppColors.border),
          ),

          // تحديد شكل الحدود عندما يكون الحقل غير محدد
          enabledBorder: OutlineInputBorder(
            // جعل زوايا الحقل دائرية
            borderRadius: BorderRadius.circular(12),

            // تحديد لون الحدود
            borderSide: const BorderSide(color: AppColors.border),
          ),

          // تحديد شكل الحدود عندما يختار المستخدم الحقل
          focusedBorder: OutlineInputBorder(
            // جعل زوايا الحقل دائرية
            borderRadius: BorderRadius.circular(12),

            // تغيير لون الحدود إلى البنفسجي وزيادة سمكها
            borderSide: const BorderSide(color: AppColors.purple, width: 1.5),
          ),
        ),
      ),

      // هذه الأسماء نستخدمها للانتقال بين الشاشات من أي ملف.
      // تحديد شاشة تسجيل الدخول لتكون أول شاشة تظهر عند تشغيل التطبيق
      initialRoute: LoginScreen.routeName,

      // ربط أسماء المسارات بالشاشات التي تفتح عند استخدامها
      routes: {
        // فتح الشاشة الرئيسية عند استخدام مسارها
        HomeScreen.routeName: (_) => const HomeScreen(),

        // فتح شاشة المهام
        TasksScreen.routeName: (_) => const TasksScreen(),

        // فتح شاشة إضافة مهمة جديدة
        AddTaskScreen.routeName: (_) => const AddTaskScreen(),

        // فتح شاشة الاختبارات
        ExamsScreen.routeName: (_) => const ExamsScreen(),

        // فتح شاشة تسجيل الدخول
        LoginScreen.routeName: (_) => const LoginScreen(),

        // فتح شاشة إنشاء حساب جديد
        SignupScreen.routeName: (_) => const SignupScreen(),
      },
    );
  }
}
