import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api_service.dart';

// تحويل التاريخ إلى صيغة YYYY-MM-DD
String? _formatDate(DateTime? date) {
  if (date == null) return null;

  final year = date.year.toString();
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');

  return '$year-$month-$day';
}

// كلاس يمثل مهمة دراسية
class StudyTask {
  StudyTask({
    this.id,
    required this.title,
    required this.subject,
    required this.priority,
    this.dueDate,
    this.done = false,
  });

  final int? id;
  final String title;
  final String subject;
  final String priority;
  final DateTime? dueDate;
  bool done;
}

// كلاس يمثل اختباراً
class StudyExam {
  StudyExam({
    this.id,
    required this.subject,
    required this.date,
  });

  final int? id;
  final String subject;
  final DateTime date;
}

// كلاس يمثل حصة دراسية

class ScheduleItem {
  ScheduleItem({
    this.id,
    required this.day,
    required this.time,
    required this.subject,
    required this.location,
  });

  final int? id;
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

  // حالة تحميل المهام
  bool isLoadingTasks = false;
  String? tasksError;

  // حالة تحميل الاختبارات
  bool isLoadingExams = false;
  String? examsError;

  // استرجاع اسم المستخدم المحفوظ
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

  // ================= TASKS =================

  // Mock Data القديمة للمهام - محفوظة للعرض والتوثيق
  final List<StudyTask> mockTasks = [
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

  // قائمة المهام الفعلية القادمة من قاعدة البيانات
  final List<StudyTask> tasks = [];

  // تحميل المهام من قاعدة البيانات
  Future<void> loadTasks() async {
    isLoadingTasks = true;
    tasksError = null;
    notifyListeners();

    try {
      final serverTasks = await ApiService.getTasks();

      final loadedTasks = serverTasks.map((task) {
        final rawDate = task['due_date'];
        final rawDone = task['done'];

        return StudyTask(
          id: int.parse(task['id'].toString()),
          title: task['title'].toString(),
          subject: task['subject'].toString(),
          priority: task['priority'].toString(),
          dueDate:
              rawDate == null ? null : DateTime.tryParse(rawDate.toString()),
          done: rawDone == true ||
              rawDone.toString() == '1' ||
              rawDone.toString().toLowerCase() == 'true',
        );
      }).toList();

      tasks
        ..clear()
        ..addAll(loadedTasks);
    } catch (error) {
      tasksError = error.toString();
    } finally {
      isLoadingTasks = false;
      notifyListeners();
    }
  }

  // إضافة مهمة إلى قاعدة البيانات
  Future<void> addTask(StudyTask task) async {
    await ApiService.addTask(
      title: task.title,
      subject: task.subject,
      priority: task.priority,
      dueDate: _formatDate(task.dueDate),
    );

    await loadTasks();

    if (tasksError != null) {
      throw Exception(tasksError);
    }
  }

  // تحديث حالة المهمة في قاعدة البيانات
  Future<void> toggleTask(StudyTask task, bool done) async {
    if (task.id == null) {
      throw Exception('Task ID is missing. Please reload tasks.');
    }

    await ApiService.updateTask(
      id: task.id!,
      title: task.title,
      subject: task.subject,
      priority: task.priority,
      done: done,
      dueDate: _formatDate(task.dueDate),
    );

    task.done = done;
    notifyListeners();
  }

  // ================= EXAMS =================

  // Mock Data القديمة للاختبارات - محفوظة للعرض والتوثيق
  final List<StudyExam> mockExams = [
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

  // قائمة الاختبارات الفعلية من قاعدة البيانات
  final List<StudyExam> exams = [];

  // تحميل الاختبارات من قاعدة البيانات
  Future<void> loadExams() async {
    isLoadingExams = true;
    examsError = null;
    notifyListeners();

    try {
      final serverExams = await ApiService.getExams();

      final loadedExams = serverExams.map((exam) {
        return StudyExam(
          id: int.parse(exam['id'].toString()),
          subject: exam['subject'].toString(),
          date: DateTime.parse(exam['exam_date'].toString()),
        );
      }).toList();

      exams
        ..clear()
        ..addAll(loadedExams);

      exams.sort((a, b) => a.date.compareTo(b.date));
    } catch (error) {
      examsError = error.toString();
    } finally {
      isLoadingExams = false;
      notifyListeners();
    }
  }

  // إضافة اختبار إلى قاعدة البيانات
  Future<void> addExam(StudyExam exam) async {
    await ApiService.addExam(
      subject: exam.subject,
      date: exam.date,
    );

    await loadExams();

    if (examsError != null) {
      throw Exception(examsError);
    }
  }

  // حذف اختبار من قاعدة البيانات
  Future<void> deleteExam(StudyExam exam) async {
    if (exam.id == null) {
      throw Exception('Exam ID is missing. Please reload exams.');
    }

    await ApiService.deleteExam(exam.id!);
    await loadExams();

    if (examsError != null) {
      throw Exception(examsError);
    }
  }

  // ================= SCHEDULE =================

  // المواعيد الدراسية المحفوظة في قاعدة البيانات
  final List<ScheduleItem> schedule = [];

  bool isLoadingSchedule = false;
  String? scheduleError;

  // تحميل المواعيد من قاعدة البيانات
  Future<void> loadSchedule() async {
    isLoadingSchedule = true;
    scheduleError = null;
    notifyListeners();

    try {
      final items = await ApiService.getSchedule();

      schedule
        ..clear()
        ..addAll(items.map((item) {
          return ScheduleItem(
            id: int.parse(item['id'].toString()),
            day: item['day'].toString(),
            time: item['time'].toString(),
            subject: item['subject'].toString(),
            location: item['location'].toString(),
          );
        }));
    } catch (e) {
      scheduleError = e.toString();
    } finally {
      isLoadingSchedule = false;
      notifyListeners();
    }
  }

  // إضافة موعد جديد
  Future<void> addScheduleItem(ScheduleItem item) async {
    await ApiService.addSchedule(
      day: item.day,
      time: item.time,
      subject: item.subject,
      location: item.location,
    );

    await loadSchedule();
  }

  // حذف موعد
  Future<void> deleteScheduleItem(ScheduleItem item) async {
    if (item.id == null) {
      throw Exception('Invalid schedule item ID.');
    }

    await ApiService.deleteSchedule(item.id!);
    await loadSchedule();
  }

  // الحسابات التجريبية القديمة
  final Map<String, String> _accounts = {
    'student@example.com': 'study123',
  };

  // عدد المهام المكتملة
  int get completedTasks => tasks.where((task) => task.done).length;

  // نسبة إنجاز المهام
  double get progress => tasks.isEmpty ? 0 : completedTasks / tasks.length;

  // إنشاء حساب تجريبي قديم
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
}
