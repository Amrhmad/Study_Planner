import 'package:flutter/material.dart';

import '../main.dart';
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

  @override
  void initState() {
    super.initState();
    data.loadExams();
  }

  // إضافة اختبار وحفظه في قاعدة البيانات
  Future<void> _addExam() async {
    final subject = TextEditingController();
    DateTime? date;
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Exam'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  // ربط الحقل بالمتحكم لتخزين النص
                  onChanged: (value) {
                  subject = value;
                  },

                  // تحديد النص الظاهر داخل الحقل
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a subject'
                      : null,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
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
                    );

                    if (picked != null) {
                      setDialogState(() {
                        date = picked;
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_month),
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
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate() && date != null) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (!mounted) {
      subject.dispose();
      return;
    }

    if (result == true && date != null) {
      try {
        await data.addExam(
          StudyExam(
           subject: subject.trim(),
            date: date!,
          ),
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exam added successfully.'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add exam: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

   
  }

  // حذف اختبار من قاعدة البيانات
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
        title: const Text('Delete Exam'),
        content: Text(
          'Are you sure you want to delete "${exam.subject}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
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
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete exam: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: data,
      builder: (context, _) {
        final exams = [...data.exams]..sort((a, b) => a.date.compareTo(b.date));

        final now = DateTime.now();

        final upcoming = exams.where((exam) {
          final examDay = DateTime(
            exam.date.year,
            exam.date.month,
            exam.date.day,
          );

          final today = DateTime(now.year, now.month, now.day);

          return !examDay.isBefore(today);
        }).toList();

        final StudyExam? next = upcoming.isEmpty ? null : upcoming.first;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Upcoming Exams'),
            actions: [
              IconButton(
                onPressed: data.isLoadingExams ? null : data.loadExams,
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh exams',
              ),
            ],
          ),
          body: Builder(
            builder: (context) {
              if (data.isLoadingExams && exams.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(),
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
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Could not load exams.\n${data.examsError}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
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
                padding: const EdgeInsets.all(20),
                children: [
                  if (next != null)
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
                            'Next Exam',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            next.subject,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${next.date.day}/${next.date.month}/${next.date.year}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            DateTime(
                                      next.date.year,
                                      next.date.month,
                                      next.date.day,
                                    )
                                        .difference(
                                          DateTime(
                                              now.year, now.month, now.day),
                                        )
                                        .inDays ==
                                    0
                                ? 'Today'
                                : '${DateTime(next.date.year, next.date.month, next.date.day).difference(DateTime(now.year, now.month, now.day)).inDays} days left',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    )
                  else
                    const Text(
                      'No upcoming exams. Add an exam to get started.',
                    ),
                  const SizedBox(height: 24),
                  const Text(
                    'All Exams',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (exams.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No exams yet. Add your first exam.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ...exams.map(
                    (exam) => Card(
                      elevation: 0,
                      color: const Color(0xFFFAFAFF),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.lightPurple,
                          child: Icon(
                            Icons.school,
                            color: AppColors.purple,
                          ),
                        ),
                        title: Text(exam.subject),
                        subtitle: Text(
                          '${exam.date.day}/${exam.date.month}/${exam.date.year}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Delete exam',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => _deleteExam(exam),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _addExam,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Exam'),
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
