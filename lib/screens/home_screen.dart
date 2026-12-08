import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../app_state.dart';
import '../widgets/app_bottom_nav.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  static const routeName = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? profileImage;

  @override
  void initState() {
    super.initState();

    loadProfileImage();

    // تحميل المهام من قاعدة البيانات عند فتح الصفحة
    StudyPlannerState.instance.loadTasks();
  }

  Future<void> loadProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedImage = prefs.getString('profile_image');

      String? cleanBase64;

      if (savedImage != null && savedImage.isNotEmpty) {
        cleanBase64 =
            savedImage.contains(',') ? savedImage.split(',').last : savedImage;

        base64Decode(cleanBase64);
      }

      if (!mounted) return;

      setState(() {
        profileImage = cleanBase64;
      });
    } catch (e) {
      debugPrint('Profile image loading error: $e');

      if (!mounted) return;

      setState(() {
        profileImage = null;
      });
    }
  }

  Future<void> toggleTask(StudyTask task, bool done) async {
    try {
      await StudyPlannerState.instance.toggleTask(task, done);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update task: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = StudyPlannerState.instance;

    return AnimatedBuilder(
      animation: data,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${data.currentName}',
                          style: const TextStyle(
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Ready to study?',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        ProfileScreen.routeName,
                      );

                      await loadProfileImage();
                    },
                    borderRadius: BorderRadius.circular(30),
                    child: CircleAvatar(
                      radius: 27,
                      backgroundColor: AppColors.lightPurple,
                      backgroundImage: profileImage != null
                          ? MemoryImage(base64Decode(profileImage!))
                          : null,
                      child: profileImage == null
                          ? const Icon(
                              Icons.person,
                              color: AppColors.purple,
                              size: 30,
                            )
                          : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'Today’s Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.purple,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Task Progress',
                      style: TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      data.isLoadingTasks
                          ? 'Loading...'
                          : '${(data.progress * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.isLoadingTasks
                          ? 'Loading your tasks'
                          : '${data.completedTasks} of ${data.tasks.length} tasks completed',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: data.isLoadingTasks ? null : data.progress,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Today’s Tasks',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/tasks');
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),

              // حالة تحميل المهام
              if (data.isLoadingTasks)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )

              // حالة وجود خطأ
              else if (data.tasksError != null)
                Column(
                  children: [
                    Text(
                      'Could not load tasks.\n${data.tasksError}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        data.loadTasks();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                )

              // حالة عدم وجود مهام
              else if (data.tasks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No tasks yet. Add your first task.'),
                )

              // عرض المهام المحملة من قاعدة البيانات
              else
                ...data.tasks.take(3).map(
                      (task) => Card(
                        color: const Color(0xFFFAFAFF),
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: CheckboxListTile(
                          value: task.done,
                          activeColor: AppColors.purple,
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration:
                                  task.done ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: Text(task.subject),
                          onChanged: (value) {
                            toggleTask(task, value ?? false);
                          },
                        ),
                      ),
                    ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/add-task');
                },
                icon: const Icon(Icons.add),
                label: const Text('Add New Task'),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(selectedIndex: 0),
      ),
    );
  }
}
