import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/api_service.dart';
import '../widgets/app_bottom_nav.dart';

class TasksScreen extends StatefulWidget {
  static const routeName = '/tasks';

  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final data = StudyPlannerState.instance;

  final Set<int> deletingTasks = {};

  static const Color background = Color(0xFF11152B);
  static const Color cardColor = Color(0xFF222744);
  static const Color purple = Color(0xFF9B89FF);
  static const Color muted = Color(0xFFB8BBD1);
  static const Color white = Colors.white;
  static const Color green = Color(0xFF54C6A5);

  @override
  void initState() {
    super.initState();
    data.loadTasks();
  }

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
          backgroundColor: const Color(0xFFB83D55),
        ),
      );
    }
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    String taskTitle,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text(
          'Delete Task',
          style: TextStyle(color: white),
        ),
        content: Text(
          'Are you sure you want to delete "$taskTitle"?',
          style: const TextStyle(color: muted),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text(
              'Cancel',
              style: TextStyle(color: muted),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB83D55),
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

      await data.loadTasks();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task deleted successfully.'),
          backgroundColor: Color(0xFF238B70),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete task: $error'),
          backgroundColor: const Color(0xFFB83D55),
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

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFFF8290);
      case 'medium':
        return const Color(0xFFE8C77A);
      case 'low':
        return green;
      default:
        return purple;
    }
  }

  Widget _buildPriorityBadge(String priority) {
    final color = _priorityColor(priority);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        priority,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTaskCard(StudyTask task) {
    final isDeleting = task.id != null && deletingTasks.contains(task.id);

    final dueDate = task.dueDate == null
        ? null
        : '${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: task.done
              ? green.withValues(alpha: 0.25)
              : const Color(0xFF343B60),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Checkbox(
              value: task.done,
              activeColor: green,
              checkColor: background,
              side: const BorderSide(
                color: Color(0xFF8D91AE),
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              onChanged: (value) {
                if (value != null) {
                  _toggleTask(context, task, value);
                }
              },
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      color: task.done ? muted : white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    task.subject,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _buildPriorityBadge(task.priority),
                      if (dueDate != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              color: muted,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              dueDate,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            IconButton(
              tooltip: 'Delete task',
              onPressed: task.id == null || isDeleting
                  ? null
                  : () => _deleteTask(context, task),
              icon: isDeleting
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: purple,
                      ),
                    )
                  : const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFFF8290),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    final total = data.tasks.length;
    final completed = data.completedTasks;
    final progress = data.progress;
    final percentage = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF302B59),
            Color(0xFF252B52),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: purple.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.insights_rounded,
                color: purple,
                size: 23,
              ),
              SizedBox(width: 10),
              Text(
                'Your Task Progress',
                style: TextStyle(
                  color: white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 9),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '$completed of $total completed',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: const Color(0xFF49466F),
              valueColor: const AlwaysStoppedAnimation<Color>(purple),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 35,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF343B60),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.task_alt_rounded,
            color: purple,
            size: 48,
          ),
          SizedBox(height: 14),
          Text(
            'No tasks yet',
            style: TextStyle(
              color: white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Add your first task and start organizing your studies.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: data,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            foregroundColor: white,
            elevation: 0,
            title: const Text(
              'My Tasks',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh Tasks',
                onPressed: data.isLoadingTasks ? null : data.loadTasks,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: purple,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (data.isLoadingTasks && data.tasks.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(color: purple),
                );
              }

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
                          color: Color(0xFFFF8290),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Could not load tasks.\n${data.tasksError}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: white),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: background,
                          ),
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
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 25),
                children: [
                  _buildProgressCard(),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'All Tasks',
                        style: TextStyle(
                          color: white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${data.tasks.length} tasks',
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (data.tasks.isEmpty)
                    _buildEmptyState()
                  else
                    ...data.tasks.map(_buildTaskCard),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/add-task');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: background,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(
                        'Add New Task',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              );
            },
          ),
          bottomNavigationBar: const AppBottomNav(
            selectedIndex: 1,
          ),
        );
      },
    );
  }
}
