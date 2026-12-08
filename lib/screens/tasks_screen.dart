import 'package:flutter/material.dart';

import '../main.dart';
import '../app_state.dart';
import '../services/api_service.dart';
import '../widgets/app_bottom_nav.dart';

// شاشة إدارة المهام
class TasksScreen extends StatefulWidget {
  static const routeName = '/tasks';

  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final data = StudyPlannerState.instance;

  // معرفات المهام التي يجري حذفها
  final Set<int> deletingTasks = {};

  @override
  void initState() {
    super.initState();
    data.loadTasks();
  }

  // تغيير حالة المهمة وحفظها في قاعدة البيانات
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

  // إظهار رسالة تأكيد قبل حذف المهمة
  Future<bool> _confirmDelete(
    BuildContext context,
    String taskTitle,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete "$taskTitle"?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  // حذف المهمة من قاعدة البيانات
  Future<void> _deleteTask(
    BuildContext context,
    StudyTask task,
  ) async {
    if (task.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task ID is missing. Please refresh tasks.'),
        ),
      );
      return;
    }

    final confirmed = await _confirmDelete(context, task.title);

    if (!confirmed || !context.mounted) return;

    setState(() {
      deletingTasks.add(task.id!);
    });

    try {
      await ApiService.deleteTask(task.id!);

      if (!context.mounted) return;

      // تحديث القائمة بعد نجاح الحذف من قاعدة البيانات
      await data.loadTasks();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task deleted successfully.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete task: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted && task.id != null) {
        setState(() {
          deletingTasks.remove(task.id!);
        });
      }
    }
  }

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
            // حالة تحميل المهام
            if (data.isLoadingTasks && data.tasks.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // حالة فشل تحميل المهام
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

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // عدد المهام المكتملة
                Text(
                  '${data.completedTasks} of ${data.tasks.length} tasks completed',
                  style: const TextStyle(
                    color: AppColors.muted,
                  ),
                ),

                const SizedBox(height: 12),

                // نسبة الإنجاز
                LinearProgressIndicator(
                  value: data.progress,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                ),

                const SizedBox(height: 16),

                // حالة عدم وجود مهام
                if (data.tasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No tasks yet. Add your first task.',
                      textAlign: TextAlign.center,
                    ),
                  ),

                // عرض المهام
                ...data.tasks.map(
                  (task) => Card(
                    elevation: 0,
                    color: const Color(0xFFFAFAFF),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: CheckboxListTile(
                      activeColor: AppColors.purple,
                      value: task.done,
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration:
                              task.done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(
                        '${task.subject} • ${task.priority}'
                        '${task.dueDate == null ? '' : ' • Due ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}'}',
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          _toggleTask(context, task, value);
                        }
                      },
                      secondary: IconButton(
                        tooltip: 'Delete task',
                        icon: deletingTasks.contains(task.id)
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                        onPressed:
                            task.id == null || deletingTasks.contains(task.id)
                                ? null
                                : () {
                                    _deleteTask(context, task);
                                  },
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // إضافة مهمة
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, '/add-task');
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Task'),
                ),

                const SizedBox(height: 8),

                // تحديث قائمة المهام
                TextButton.icon(
                  onPressed: data.isLoadingTasks ? null : data.loadTasks,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh Tasks'),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: const AppBottomNav(
          selectedIndex: 1,
        ),
      ),
    );
  }
}
