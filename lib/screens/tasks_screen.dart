import 'package:flutter/material.dart'; // استيراد مكتبة Flutter لبناء الواجهات
import '../main.dart'; // استيراد الملف الرئيسي للوصول إلى AppColors
import '../app_state.dart'; // استيراد بيانات المهام وإدارة حالتها
import '../widgets/app_bottom_nav.dart'; // استيراد شريط التنقل السفلي

// إنشاء كلاس شاشة المهام
class TasksScreen extends StatefulWidget {
  // اسم المسار المستخدم للوصول إلى شاشة المهام
  static const routeName = '/tasks';

  // المُنشئ الخاص بالشاشة
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  // الحصول على النسخة المشتركة من بيانات التطبيق
  final data = StudyPlannerState.instance;

  // تحميل المهام من قاعدة البيانات عند فتح الشاشة
  @override
  void initState() {
    super.initState();
    data.loadTasks();
  }

  // تغيير حالة المهمة وحفظ التغيير في قاعدة البيانات
  Future<void> _toggleTask(
    BuildContext context,
    StudyTask task,
    bool done,
  ) async {
    try {
      await data.toggleTask(task, done);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update task: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // بناء واجهة الشاشة
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: data,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('My Tasks'),
        ),

        body: Builder(
          builder: (context) {
            // عرض مؤشر التحميل أثناء جلب المهام
            if (data.isLoadingTasks && data.tasks.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // عرض رسالة الخطأ إذا فشل تحميل المهام
            if (data.tasksError != null && data.tasks.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Could not load tasks.\n${data.tasksError}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: data.loadTasks,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // عرض المهام المحمّلة من السيرفر
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // عرض عدد المهام المكتملة من إجمالي المهام
                Text(
                  '${data.completedTasks} of ${data.tasks.length} tasks completed',
                  style: const TextStyle(
                    color: AppColors.muted,
                  ),
                ),

                const SizedBox(height: 12),

                // شريط يوضح نسبة إنجاز المهام
                LinearProgressIndicator(
                  value: data.progress,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                ),

                const SizedBox(height: 16),

                // رسالة تظهر إذا لم توجد مهام
                if (data.tasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No tasks yet. Add your first task.',
                      textAlign: TextAlign.center,
                    ),
                  ),

                // عرض جميع المهام القادمة من قاعدة البيانات
                ...data.tasks.map(
                  (task) => Card(
                    elevation: 0,
                    color: const Color(0xFFFAFAFF),
                    child: CheckboxListTile(
                      activeColor: AppColors.purple,
                      value: task.done,

                      // عنوان المهمة
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration:
                              task.done ? TextDecoration.lineThrough : null,
                        ),
                      ),

                      // تفاصيل المهمة
                      subtitle: Text(
                        '${task.subject} • ${task.priority}'
                        '${task.dueDate == null ? '' : ' • Due ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}'}',
                      ),

                      // حفظ حالة الإنجاز في قاعدة البيانات
                      onChanged: (value) {
                        if (value != null) {
                          _toggleTask(context, task, value);
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // زر فتح شاشة إضافة مهمة جديدة
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, '/add-task');
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Task'),
                ),

                // زر إعادة تحميل المهام
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: data.isLoadingTasks ? null : data.loadTasks,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh Tasks'),
                ),
              ],
            );
          },
        ),

        // شريط التنقل السفلي
        bottomNavigationBar: const AppBottomNav(
          selectedIndex: 1,
        ),
      ),
    );
  }
}
