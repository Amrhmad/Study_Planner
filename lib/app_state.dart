import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// كلاس يمثل مهمة دراسية
class StudyTask {
  StudyTask({
    required this.title,
    required this.subject,
    required this.priority,
    this.dueDate,
    this.done = false,
  });

  final String title;
  final String subject;
  final String priority;
  final DateTime? dueDate;
  bool done;
}

// كلاس يمثل اختباراً
class StudyExam {
  StudyExam({required this.subject, required this.date});

  final String subject;
  final DateTime date;
}

// كلاس يمثل حصة دراسية
class ScheduleItem {
  ScheduleItem({
    required this.day,
    required this.time,
    required this.subject,
    required this.location,
  });

  final String day;
  final String time;
  final String subject;
  final String location;
}

// إدارة بيانات التطبيق المشتركة
class StudyPlannerState extends ChangeNotifier {
  StudyPlannerState._();

  static final StudyPlannerState instance = StudyPlannerState._();

  // اسم المستخدم
  String currentName = 'Student';

  // استرجاع اسم المستخدم المحفوظ عند تشغيل التطبيق
  Future<void> loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();

    final savedName = prefs.getString('user_name');

    if (savedName != null && savedName.trim().isNotEmpty) {
      currentName = savedName;
      notifyListeners();
    }
  }

  // تغيير اسم المستخدم وحفظه
  Future<void> setCurrentName(String name) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty) return;

    currentName = cleanName;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', cleanName);

    notifyListeners();
  }

  // قائمة المهام
  final List<StudyTask> tasks = [
    StudyTask(
      title: 'Read Chapter 3',
      subject: 'Mathematics',
      priority: 'Medium',
    ),
    StudyTask(
      title: 'Finish Assignment',
      subject: 'Media Studies',
      priority: 'High',
    ),
    StudyTask(
      title: 'Review Lectures',
      subject: 'Software Engineering',
      priority: 'Low',
      done: true,
    ),
  ];

  // قائمة الاختبارات
  final List<StudyExam> exams = [
    StudyExam(
      subject: 'Linear Algebra',
      date: DateTime(2026, 10, 29),
    ),
    StudyExam(
      subject: 'Software Engineering',
      date: DateTime(2026, 11, 2),
    ),
    StudyExam(
      subject: 'Media Studies',
      date: DateTime(2026, 11, 6),
    ),
  ];

  // الجدول الدراسي
  final List<ScheduleItem> schedule = [
    ScheduleItem(
      day: 'Mon',
      time: '09:00',
      subject: 'Mathematics',
      location: 'Room 204',
    ),
    ScheduleItem(
      day: 'Mon',
      time: '11:00',
      subject: 'Media Studies',
      location: 'Lecture Hall',
    ),
    ScheduleItem(
      day: 'Mon',
      time: '14:00',
      subject: 'Software Engineering',
      location: 'Lab 2',
    ),
    ScheduleItem(
      day: 'Mon',
      time: '16:00',
      subject: 'Self-study',
      location: 'Library',
    ),
  ];

  // حسابات تجريبية قديمة
  final Map<String, String> _accounts = {
    'student@example.com': 'study123',
  };

  // عدد المهام المكتملة
  int get completedTasks => tasks.where((task) => task.done).length;

  // نسبة الإنجاز
  double get progress => tasks.isEmpty ? 0 : completedTasks / tasks.length;

  // إنشاء حساب تجريبي
  bool createAccount(String name, String email, String password) {
    final key = email.trim().toLowerCase();

    if (_accounts.containsKey(key)) return false;

    _accounts[key] = password;
    currentName = name.trim();

    notifyListeners();
    return true;
  }

  // تسجيل دخول تجريبي قديم
  bool login(String email, String password) {
    final key = email.trim().toLowerCase();

    if (_accounts[key] != password) return false;

    currentName = key == 'student@example.com' ? 'Student' : currentName;

    notifyListeners();
    return true;
  }

  // إضافة مهمة
  void addTask(StudyTask task) {
    tasks.add(task);
    notifyListeners();
  }

  // تغيير حالة المهمة
  void toggleTask(StudyTask task, bool done) {
    task.done = done;
    notifyListeners();
  }

  // إضافة اختبار
  void addExam(StudyExam exam) {
    exams.add(exam);
    exams.sort((a, b) => a.date.compareTo(b.date));
    notifyListeners();
  }

  // إضافة حصة
  void addScheduleItem(ScheduleItem item) {
    schedule.add(item);
    notifyListeners();
  }
}
