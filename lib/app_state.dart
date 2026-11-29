
import 'package:flutter/foundation.dart'; // استيراد الأدوات اللازمة لإدارة التغييرات في البيانات

// بيانات مشتركة بين الشاشات وتبقى أثناء تشغيل التطبيق.

// كلاس يمثل مهمة دراسية واحدة
class StudyTask {
  // إنشاء مهمة مع تحديد اسمها ومادتها وأولويتها، والتاريخ وحالة الإنجاز اختياريان
  StudyTask({required this.title, required this.subject, required this.priority, this.dueDate, this.done = false});

  // اسم المهمة
  final String title;

  // المادة المرتبطة بالمهمة
  final String subject;

  // مستوى أولوية المهمة
  final String priority;

  // تاريخ تسليم المهمة، ويمكن أن يكون فارغًا
  final DateTime? dueDate;

  // حالة المهمة: مكتملة أو غير مكتملة
  bool done;
}

// كلاس يمثل اختبارًا واحدًا
class StudyExam {
  // إنشاء اختبار مع تحديد المادة والتاريخ
  StudyExam({required this.subject, required this.date});

  // اسم المادة التي سيكون فيها الاختبار
  final String subject;

  // تاريخ الاختبار
  final DateTime date;
}

// كلاس يمثل حصة أو عنصرًا في الجدول الدراسي
class ScheduleItem {
  // إنشاء عنصر جدول مع تحديد اليوم والوقت والمادة والمكان
  ScheduleItem({required this.day, required this.time, required this.subject, required this.location});

  // اليوم الذي ستُعقد فيه الحصة
  final String day;

  // وقت الحصة
  final String time;

  // اسم المادة
  final String subject;

  // مكان الحصة
  final String location;
}

// كلاس لإدارة بيانات التطبيق المشتركة وإبلاغ الشاشات عند حدوث تغيير
class StudyPlannerState extends ChangeNotifier {
  // مُنشئ خاص لمنع إنشاء نسخ متعددة من هذا الكلاس من الخارج
  StudyPlannerState._();

  // إنشاء نسخة واحدة مشتركة تستخدمها جميع الشاشات
  static final StudyPlannerState instance = StudyPlannerState._();

  // قائمة المهام الافتراضية التي تظهر عند تشغيل التطبيق
  final List<StudyTask> tasks = [
    // مهمة قراءة الفصل الثالث في مادة الرياضيات
    StudyTask(title: 'Read Chapter 3', subject: 'Mathematics', priority: 'Medium'),

    // مهمة إنهاء الواجب في دراسات الإعلام
    StudyTask(title: 'Finish Assignment', subject: 'Media Studies', priority: 'High'),

    // مهمة مراجعة المحاضرات في هندسة البرمجيات، وهي مكتملة افتراضيًا
    StudyTask(title: 'Review Lectures', subject: 'Software Engineering', priority: 'Low', done: true),
  ];

  // قائمة الاختبارات الافتراضية
  final List<StudyExam> exams = [
    // اختبار الجبر الخطي
    StudyExam(subject: 'Linear Algebra', date: DateTime(2026, 10, 29)),

    // اختبار هندسة البرمجيات
    StudyExam(subject: 'Software Engineering', date: DateTime(2026, 11, 2)),

    // اختبار دراسات الإعلام
    StudyExam(subject: 'Media Studies', date: DateTime(2026, 11, 6)),
  ];

  // قائمة الحصص الافتراضية في الجدول الدراسي
  final List<ScheduleItem> schedule = [
    // حصة الرياضيات يوم الاثنين الساعة التاسعة صباحًا
    ScheduleItem(day: 'Mon', time: '09:00', subject: 'Mathematics', location: 'Room 204'),

    // حصة دراسات الإعلام يوم الاثنين الساعة الحادية عشرة
    ScheduleItem(day: 'Mon', time: '11:00', subject: 'Media Studies', location: 'Lecture Hall'),

    // حصة هندسة البرمجيات يوم الاثنين الساعة الثانية ظهرًا
    ScheduleItem(day: 'Mon', time: '14:00', subject: 'Software Engineering', location: 'Lab 2'),

    // وقت الدراسة الذاتية يوم الاثنين الساعة الرابعة عصرًا
    ScheduleItem(day: 'Mon', time: '16:00', subject: 'Self-study', location: 'Library'),
  ];

  // حساب تجريبي للتشغيل. البيانات لا تُحفظ بعد إغلاق التطبيق.
  // تخزين الحسابات بحيث يكون البريد الإلكتروني هو المفتاح وكلمة المرور هي القيمة
  final Map<String, String> _accounts = {'student@example.com': 'study123'};

  // اسم المستخدم الحالي، ويكون Student افتراضيًا
  String currentName = 'Student';

  // حساب عدد المهام المكتملة
  int get completedTasks => tasks.where((task) => task.done).length;

  // حساب نسبة إنجاز المهام، وإرجاع صفر إذا لم توجد مهام
  double get progress => tasks.isEmpty ? 0 : completedTasks / tasks.length;

  // دالة إنشاء حساب جديد
  bool createAccount(String name, String email, String password) {
    // إزالة المسافات الزائدة من البريد وتحويله إلى أحرف صغيرة
    final key = email.trim().toLowerCase();

    // رفض إنشاء الحساب إذا كان البريد الإلكتروني مسجلًا مسبقًا
    if (_accounts.containsKey(key)) return false;

    // حفظ البريد الإلكتروني وكلمة المرور في الذاكرة
    _accounts[key] = password;

    // تعيين اسم المستخدم الحالي بعد إزالة المسافات الزائدة
    currentName = name.trim();

    // إبلاغ الشاشات بأن بيانات التطبيق تغيرت
    notifyListeners();

    // إرجاع true للدلالة على نجاح إنشاء الحساب
    return true;
  }

  // دالة التحقق من بيانات تسجيل الدخول
  bool login(String email, String password) {
    // إزالة المسافات الزائدة من البريد وتحويله إلى أحرف صغيرة
    final key = email.trim().toLowerCase();

    // التحقق من أن كلمة المرور تطابق كلمة المرور المحفوظة
    if (_accounts[key] != password) return false;

    // استخدام اسم Student للحساب التجريبي، مع إبقاء الاسم الحالي للحسابات الأخرى
    currentName = key == 'student@example.com' ? 'Student' : currentName;

    // إبلاغ الشاشات بأن بيانات التطبيق تغيرت
    notifyListeners();

    // إرجاع true للدلالة على نجاح تسجيل الدخول
    return true;
  }

  // إضافة مهمة جديدة إلى قائمة المهام وإبلاغ الشاشات بالتغيير
  void addTask(StudyTask task) { tasks.add(task); notifyListeners(); }

  // تغيير حالة المهمة إلى مكتملة أو غير مكتملة ثم تحديث الشاشات
  void toggleTask(StudyTask task, bool done) { task.done = done; notifyListeners(); }

  // إضافة اختبار جديد وترتيب الاختبارات حسب التاريخ ثم تحديث الشاشات
  void addExam(StudyExam exam) { exams.add(exam); exams.sort((a,b) => a.date.compareTo(b.date)); notifyListeners(); }

  // إضافة حصة جديدة إلى الجدول الدراسي وإبلاغ الشاشات بالتغيير
  void addScheduleItem(ScheduleItem item) { schedule.add(item); notifyListeners(); }
}
