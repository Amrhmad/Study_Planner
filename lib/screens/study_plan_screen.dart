import 'package:flutter/material.dart';
import '../services/api_service.dart';

class StudyPlanScreen extends StatefulWidget {
  static const String routeName = '/study-plan';

  const StudyPlanScreen({super.key});

  @override
  State<StudyPlanScreen> createState() => _StudyPlanScreenState();
}

class _StudyPlanScreenState extends State<StudyPlanScreen> {
  static const Color backgroundColor = Color(0xFF11152B);
  static const Color cardColor = Color(0xFF222744);
  static const Color purpleColor = Color(0xFF9B89FF);
  static const Color mutedColor = Color(0xFFB8BBD1);
  static const Color goldColor = Color(0xFFE8C77A);

  int _availableMinutes = 180;
  String _language = 'ar';

  bool _loading = false;
  bool _saving = false;
  bool _saved = false;

  Map<String, dynamic>? _plan;
  String? _errorMessage;

  Future<void> _generatePlan() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
      _plan = null;
      _saved = false;
    });

    try {
      final result = await ApiService.generateStudyPlan(
        availableMinutes: _availableMinutes,
        language: _language,
      );

      if (!mounted) return;

      setState(() {
        _plan = result;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _savePlan() async {
    if (_plan == null || _saving || _saved) return;

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      final count = await ApiService.saveStudyPlanToSchedule(_plan!);

      if (!mounted) return;

      setState(() {
        _saved = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count > 0
                ? 'Successfully saved $count study sessions to your schedule!'
                : 'No study sessions were available to save.',
          ),
          backgroundColor: const Color(0xFF287D60),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF35305F),
            Color(0xFF242747),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: purpleColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: purpleColor.withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: purpleColor,
              size: 30,
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'Your Personal AI Study Planner',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Generate a personalized 7-day study plan based on your tasks, '
            'subjects, and upcoming exams.',
            style: TextStyle(
              color: mutedColor,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 17),
          const Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                color: goldColor,
                size: 17,
              ),
              SizedBox(width: 7),
              Text(
                '7-day personalized schedule',
                style: TextStyle(
                  color: goldColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: goldColor, size: 20),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      dropdownColor: cardColor,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: mutedColor),
        prefixIcon: Icon(icon, color: purpleColor),
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF343B5D)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF343B5D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: purpleColor,
            width: 1.5,
          ),
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      height: 55,
      child: ElevatedButton.icon(
        onPressed: _loading ? null : _generatePlan,
        icon: _loading
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.auto_awesome_rounded),
        label: Text(
          _loading ? 'Generating Plan...' : 'Generate 7-Day Study Plan',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: purpleColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: purpleColor.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 3,
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF572B3B),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.redAccent.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.redAccent,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanContent() {
    final title = _plan!['title']?.toString() ?? 'Your Study Plan';
    final summary = _plan!['summary']?.toString() ?? '';
    final days = _plan!['days'] as List? ?? [];
    final tips = _plan!['tips'] as List? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        _buildSectionTitle('Your Generated Plan', Icons.event_note_rounded),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF343B5D)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (summary.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  summary,
                  style: const TextStyle(
                    color: mutedColor,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
              const SizedBox(height: 15),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    color: purpleColor,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '${days.length} days planned',
                    style: const TextStyle(
                      color: purpleColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ...days.map((day) {
          if (day is! Map) {
            return const SizedBox.shrink();
          }
          return _buildDayCard(day);
        }),
        if (tips.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildSectionTitle(
            'AI Study Tips',
            Icons.lightbulb_outline_rounded,
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF343B5D)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: tips.map((tip) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.tips_and_updates_outlined,
                        color: goldColor,
                        size: 20,
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          tip.toString(),
                          style: const TextStyle(
                            color: mutedColor,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 22),
        SizedBox(
          height: 55,
          child: ElevatedButton.icon(
            onPressed: (_saving || _saved) ? null : _savePlan,
            icon: _saving
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(
                    _saved
                        ? Icons.check_circle_rounded
                        : Icons.save_alt_rounded,
                  ),
            label: Text(
              _saving
                  ? 'Saving to Schedule...'
                  : _saved
                      ? 'Saved to My Schedule'
                      : 'Save to My Schedule',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _saved ? const Color(0xFF287D60) : purpleColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  _saved ? const Color(0xFF287D60) : purpleColor,
              disabledForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        if (_saved) ...[
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_outline,
                color: Color(0xFF55D6A0),
                size: 17,
              ),
              SizedBox(width: 7),
              Flexible(
                child: Text(
                  'Your study sessions have been added to your schedule.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF55D6A0),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDayCard(Map day) {
    final dayName = day['dayName']?.toString() ?? '';
    final date = day['date']?.toString() ?? '';
    final sessions = day['sessions'] as List? ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF343B5D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: purpleColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_today_rounded,
                  color: purpleColor,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  dayName.isEmpty ? date : dayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (date.isNotEmpty)
                Text(
                  date,
                  style: const TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
          const Divider(
            height: 25,
            color: Color(0xFF343B5D),
          ),
          if (sessions.isEmpty)
            const Text(
              'No study sessions planned for this day.',
              style: TextStyle(color: mutedColor),
            ),
          ...sessions.map((session) {
            if (session is! Map) {
              return const SizedBox.shrink();
            }

            final startTime = session['startTime']?.toString() ?? '';
            final duration = session['durationMinutes']?.toString() ?? '';
            final subject = session['subject']?.toString() ?? '';
            final taskTitle = session['taskTitle']?.toString() ?? '';
            final activity = session['activity']?.toString() ?? '';
            final reason = session['reason']?.toString() ?? '';

            return Container(
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: purpleColor.withValues(alpha: 0.16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 17,
                        color: goldColor,
                      ),
                      Text(
                        startTime,
                        style: const TextStyle(
                          color: goldColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      if (duration.isNotEmpty)
                        Text(
                          '($duration min)',
                          style: const TextStyle(
                            color: mutedColor,
                            fontSize: 11,
                          ),
                        ),
                    ],
                  ),
                  if (subject.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      subject,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  if (taskTitle.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(
                      'Task: $taskTitle',
                      style: const TextStyle(
                        color: mutedColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (activity.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(
                      activity,
                      style: const TextStyle(
                        color: mutedColor,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                  if (reason.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: goldColor,
                          size: 16,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            reason,
                            style: const TextStyle(
                              color: mutedColor,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(
          color: Colors.white,
          size: 26,
        ),
        title: const Text(
          'Smart Study Plan',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildIntroCard(),
              const SizedBox(height: 25),
              _buildSectionTitle(
                'Daily Available Study Time',
                Icons.timer_outlined,
              ),
              const SizedBox(height: 12),
              _buildDropdown<int>(
                value: _availableMinutes,
                label: 'Available time per day',
                icon: Icons.schedule_rounded,
                items: const [
                  DropdownMenuItem(value: 60, child: Text('1 hour')),
                  DropdownMenuItem(value: 120, child: Text('2 hours')),
                  DropdownMenuItem(value: 180, child: Text('3 hours')),
                  DropdownMenuItem(value: 240, child: Text('4 hours')),
                  DropdownMenuItem(value: 360, child: Text('6 hours')),
                  DropdownMenuItem(value: 480, child: Text('8 hours')),
                ],
                onChanged: _loading
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _availableMinutes = value;
                          });
                        }
                      },
              ),
              const SizedBox(height: 22),
              _buildSectionTitle(
                'Study Plan Language',
                Icons.language_rounded,
              ),
              const SizedBox(height: 12),
              _buildDropdown<String>(
                value: _language,
                label: 'Choose language',
                icon: Icons.translate_rounded,
                items: const [
                  DropdownMenuItem(
                    value: 'ar',
                    child: Text('العربية (Arabic)'),
                  ),
                  DropdownMenuItem(
                    value: 'en',
                    child: Text('English'),
                  ),
                ],
                onChanged: _loading
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _language = value;
                          });
                        }
                      },
              ),
              const SizedBox(height: 23),
              _buildGenerateButton(),
              if (_errorMessage != null) ...[
                const SizedBox(height: 17),
                _buildErrorCard(_errorMessage!),
              ],
              if (_plan != null) ...[
                const SizedBox(height: 25),
                _buildPlanContent(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
