import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/app_bottom_nav.dart';

class ExamsScreen extends StatefulWidget {
  static const routeName = '/exams';

  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  final data = StudyPlannerState.instance;

  static const Color background = Color(0xFF11152B);
  static const Color cardColor = Color(0xFF222744);
  static const Color purple = Color(0xFF9B89FF);
  static const Color muted = Color(0xFFB8BBD1);
  static const Color white = Colors.white;
  static const Color gold = Color(0xFFE8C77A);

  @override
  void initState() {
    super.initState();
    data.loadExams();
  }

  Future<void> _addExam() async {
    final subjectController = TextEditingController();
    DateTime? date;
    final formKey = GlobalKey<FormState>();

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: cardColor,
            title: const Text(
              'Add Exam',
              style: TextStyle(color: white),
            ),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: subjectController,
                    style: const TextStyle(color: white),
                    decoration: InputDecoration(
                      labelText: 'Subject',
                      labelStyle: const TextStyle(color: muted),
                      prefixIcon: const Icon(
                        Icons.menu_book_rounded,
                        color: purple,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF454C70),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: purple),
                      ),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a subject'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: purple,
                      side: const BorderSide(color: purple),
                    ),
                    onPressed: () async {
                      final now = DateTime.now();

                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date ?? now,
                        firstDate: DateTime(
                          now.year,
                          now.month,
                          now.day,
                        ),
                        lastDate: DateTime(now.year + 5),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: purple,
                                surface: cardColor,
                                onSurface: white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );

                      if (picked != null) {
                        setDialogState(() {
                          date = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: Text(
                      date == null
                          ? 'Choose exam date'
                          : '${date!.day}/${date!.month}/${date!.year}',
                    ),
                  ),
                ],
              ),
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
                  backgroundColor: purple,
                  foregroundColor: background,
                ),
                onPressed: () {
                  if (formKey.currentState!.validate() && date != null) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Add Exam'),
              ),
            ],
          ),
        ),
      );

      if (!mounted) return;

      if (result == true && date != null) {
        final subject = subjectController.text.trim();

        try {
          await data.addExam(
            StudyExam(
              subject: subject,
              date: date!,
            ),
          );

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Exam added successfully.'),
              backgroundColor: Color(0xFF238B70),
            ),
          );
        } catch (error) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to add exam: $error'),
              backgroundColor: const Color(0xFFB83D55),
            ),
          );
        }
      }
    } finally {
      subjectController.dispose();
    }
  }

  Future<void> _deleteExam(StudyExam exam) async {
    if (exam.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exam ID is missing. Please refresh exams.'),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text(
          'Delete Exam',
          style: TextStyle(color: white),
        ),
        content: Text(
          'Are you sure you want to delete "${exam.subject}"?',
          style: const TextStyle(color: muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: muted),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB83D55),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await data.deleteExam(exam);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exam deleted successfully.'),
          backgroundColor: Color(0xFF238B70),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete exam: $error'),
          backgroundColor: const Color(0xFFB83D55),
        ),
      );
    }
  }

  int _daysUntil(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(date.year, date.month, date.day);

    return examDay.difference(today).inDays;
  }

  Widget _buildNextExam(StudyExam exam) {
    final daysLeft = _daysUntil(exam.date);

    final status = daysLeft == 0
        ? 'TODAY'
        : daysLeft == 1
            ? 'TOMORROW'
            : '$daysLeft DAYS LEFT';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF39315F),
            Color(0xFF252B52),
            Color(0xFF202846),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: gold.withValues(alpha: 0.30),
        ),
        boxShadow: [
          BoxShadow(
            color: gold.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: gold,
                size: 22,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'NEXT EXAM',
                  style: TextStyle(
                    color: Color(0xFFF0DFAF),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 1.3,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          Text(
            exam.subject,
            style: const TextStyle(
              color: white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: muted,
                size: 17,
              ),
              const SizedBox(width: 7),
              Text(
                '${exam.date.day}/${exam.date.month}/${exam.date.year}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(color: Color(0xFF515071)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.timer_outlined,
                color: gold,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  daysLeft == 0
                      ? 'Your exam is today. Good luck!'
                      : daysLeft == 1
                          ? 'Your exam is tomorrow. Be prepared!'
                          : '$daysLeft days remaining to prepare',
                  style: const TextStyle(
                    color: white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExamCard(StudyExam exam) {
    final daysLeft = _daysUntil(exam.date);

    final Color accent = daysLeft <= 3
        ? const Color(0xFFFF8290)
        : daysLeft <= 7
            ? gold
            : const Color(0xFF67B9E8);

    final bool isPast = daysLeft < 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFF343B60),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 47,
            height: 47,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.school_rounded,
              color: accent,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.subject,
                  style: const TextStyle(
                    color: white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      color: muted,
                      size: 12,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${exam.date.day}/${exam.date.month}/${exam.date.year}',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  isPast
                      ? 'Past exam'
                      : daysLeft == 0
                          ? 'Today'
                          : daysLeft == 1
                              ? 'Tomorrow'
                              : '$daysLeft days remaining',
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete exam',
            onPressed: () => _deleteExam(exam),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFFF8290),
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
            Icons.school_outlined,
            color: purple,
            size: 48,
          ),
          SizedBox(height: 14),
          Text(
            'No exams yet',
            style: TextStyle(
              color: white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Add your upcoming exams and stay prepared.',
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
        final exams = [...data.exams]..sort((a, b) => a.date.compareTo(b.date));

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        final upcoming = exams.where((exam) {
          final examDay = DateTime(
            exam.date.year,
            exam.date.month,
            exam.date.day,
          );

          return !examDay.isBefore(today);
        }).toList();

        final StudyExam? next = upcoming.isEmpty ? null : upcoming.first;

        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            foregroundColor: white,
            iconTheme: const IconThemeData(color: white),
            elevation: 0,
            title: const Text(
              'Upcoming Exams',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                onPressed: data.isLoadingExams ? null : data.loadExams,
                tooltip: 'Refresh exams',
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
              if (data.isLoadingExams && exams.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: purple,
                  ),
                );
              }

              if (data.examsError != null && exams.isEmpty) {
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
                          'Could not load exams.\n${data.examsError}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: white),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: background,
                          ),
                          onPressed: data.loadExams,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                children: [
                  if (next != null)
                    _buildNextExam(next)
                  else
                    _buildEmptyState(),
                  const SizedBox(height: 26),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'All Exams',
                        style: TextStyle(
                          color: white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${exams.length} exams',
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (exams.isEmpty)
                    _buildEmptyState()
                  else
                    ...exams.map(_buildExamCard),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _addExam,
                      style: FilledButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: background,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(
                        'Add New Exam',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          bottomNavigationBar: const AppBottomNav(
            selectedIndex: 2,
          ),
        );
      },
    );
  }
}
