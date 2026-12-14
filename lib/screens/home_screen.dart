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

  static const Color background = Color(0xFF11152B);
  static const Color cardColor = Color(0xFF222744);
  static const Color purple = Color(0xFF9B89FF);
  static const Color muted = Color(0xFFB8BBD1);
  static const Color white = Color(0xFFFFFFFF);

  @override
  void initState() {
    super.initState();
    loadProfileImage();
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
          backgroundColor: const Color(0xFFB83D55),
        ),
      );
    }
  }

  void openAiAssistant() {
    Navigator.pushNamed(context, '/ai');
  }

  void openStudyPlan() {
    Navigator.pushNamed(context, '/study-plan');
  }

  Future<void> openProfile() async {
    await Navigator.pushNamed(
      context,
      ProfileScreen.routeName,
    );

    await loadProfileImage();
  }

  @override
  Widget build(BuildContext context) {
    final data = StudyPlannerState.instance;

    return AnimatedBuilder(
      animation: data,
      builder: (context, _) {
        final completed = data.completedTasks;
        final total = data.tasks.length;
        final progress = data.progress;
        final percentage = (progress * 100).round();

        return Scaffold(
          backgroundColor: background,
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: () async {
                await data.loadTasks();
                await loadProfileImage();
              },
              color: purple,
              backgroundColor: cardColor,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                children: [
                  _buildHeader(data.currentName),
                  const SizedBox(height: 24),
                  _buildProgressCard(
                    isLoading: data.isLoadingTasks,
                    progress: progress,
                    percentage: percentage,
                    completed: completed,
                    total: total,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.menu_book_rounded,
                          title: 'Total Tasks',
                          value: data.isLoadingTasks ? '...' : total.toString(),
                          color: purple,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.check_circle_rounded,
                          title: 'Completed',
                          value: data.isLoadingTasks
                              ? '...'
                              : completed.toString(),
                          color: const Color(0xFF54C6A5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    'Your Smart Tools',
                    subtitle: 'Everything you need to study smarter',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          title: 'Study AI',
                          subtitle: 'Your personal AI assistant',
                          icon: Icons.auto_awesome_rounded,
                          color: purple,
                          onTap: openAiAssistant,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionCard(
                          title: 'Study Plan',
                          subtitle: 'Your personalized 7-day plan',
                          icon: Icons.calendar_month_rounded,
                          color: const Color(0xFF67B9E8),
                          onTap: openStudyPlan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _buildSectionTitle(
                    "Today's Tasks",
                    subtitle: 'Stay focused and productive',
                    action: TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/tasks');
                      },
                      child: const Text(
                        'View All',
                        style: TextStyle(
                          color: purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (data.isLoadingTasks)
                    const Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(
                        child: CircularProgressIndicator(color: purple),
                      ),
                    )
                  else if (data.tasksError != null)
                    _buildErrorCard(data.tasksError!, data)
                  else if (data.tasks.isEmpty)
                    _buildEmptyTasks()
                  else
                    ...data.tasks.take(3).map(
                          (task) => _buildTaskCard(task),
                        ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, '/add-task');
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add New Task'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: purple,
                      side: const BorderSide(
                        color: Color(0xFF655A9C),
                      ),
                      backgroundColor: cardColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const AppBottomNav(selectedIndex: 0),
        );
      },
    );
  }

  // HEADER
  Widget _buildHeader(String name) {
    final displayName = name.trim().isEmpty ? 'Student' : name.trim();

    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF252B52),
            Color(0xFF51458F),
            Color(0xFF6654B9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFF9B89FF).withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.13),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'STUDY PLANNER  •  WELCOME BACK',
                  style: TextStyle(
                    color: Color(0xFFD5CFFF),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Make today count.',
                  style: TextStyle(
                    color: Color(0xFFE1DEFF),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: openProfile,
            borderRadius: BorderRadius.circular(40),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFD0C7FF),
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFE8E4FF),
                backgroundImage: profileImage != null
                    ? MemoryImage(base64Decode(profileImage!))
                    : null,
                child: profileImage == null
                    ? const Icon(
                        Icons.person_rounded,
                        color: Color(0xFF6654B9),
                        size: 29,
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PROGRESS CARD
  Widget _buildProgressCard({
    required bool isLoading,
    required double progress,
    required int percentage,
    required int completed,
    required int total,
  }) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF343B60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: purple.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: purple,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Performance',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Every step brings you closer',
                      style: TextStyle(
                        fontSize: 11,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                isLoading ? '...' : '$percentage%',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: isLoading ? null : progress,
              minHeight: 9,
              backgroundColor: const Color(0xFF414666),
              valueColor: const AlwaysStoppedAnimation<Color>(purple),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isLoading
                ? 'Loading your tasks...'
                : '$completed of $total tasks completed',
            style: const TextStyle(
              fontSize: 12,
              color: muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // STATISTICS
  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF343B60)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE
  Widget _buildSectionTitle(
    String title, {
    String? subtitle,
    Widget? action,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: white,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action != null) action,
      ],
    );
  }

  // ACTION CARD
  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: color.withValues(alpha: 0.28),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 25),
              ),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: white,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 11,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TASK CARD
  Widget _buildTaskCard(StudyTask task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF343B60)),
      ),
      child: CheckboxListTile(
        value: task.done,
        activeColor: const Color(0xFF54C6A5),
        checkColor: background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 5,
        ),
        controlAffinity: ListTileControlAffinity.leading,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: task.done ? muted : white,
            decoration: task.done ? TextDecoration.lineThrough : null,
            decorationColor: muted,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            task.subject,
            style: const TextStyle(
              fontSize: 12,
              color: muted,
            ),
          ),
        ),
        onChanged: (value) {
          toggleTask(task, value ?? false);
        },
      ),
    );
  }

  // EMPTY TASKS
  Widget _buildEmptyTasks() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 26,
        horizontal: 16,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF343B60)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 42,
            color: purple,
          ),
          SizedBox(height: 10),
          Text(
            'No tasks yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: white,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Add your first task and start planning!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }

  // ERROR CARD
  Widget _buildErrorCard(String message, StudyPlannerState data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF422B40),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF82445C)),
      ),
      child: Column(
        children: [
          Text(
            'Could not load tasks.\n$message',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFFFA9B5)),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              data.loadTasks();
            },
            icon: const Icon(Icons.refresh, color: purple),
            label: const Text(
              'Retry',
              style: TextStyle(color: purple),
            ),
          ),
        ],
      ),
    );
  }
}
