import 'package:flutter/material.dart';
import '../widgets/app_bottom_nav.dart';
import '../app_state.dart';
import '../main.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  static const String routeName = '/schedule';

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final data = StudyPlannerState.instance;

  static const List<String> days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  void initState() {
    super.initState();
    data.loadSchedule();
  }

  Future<void> _addScheduleItem() async {
    final subjectController = TextEditingController();
    final locationController = TextEditingController();

    String selectedDay = 'Mon';
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Schedule Item'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: subjectController,
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        prefixIcon: Icon(Icons.book_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedDay,
                      decoration: const InputDecoration(labelText: 'Day'),
                      items: days.map((day) {
                        return DropdownMenuItem(
                          value: day,
                          child: Text(day),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedDay = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.access_time),
                      label: Text(selectedTime.format(context)),
                      onPressed: () async {
                        final result = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );

                        if (result != null) {
                          setDialogState(() {
                            selectedTime = result;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final subject = subjectController.text.trim();
                    final location = locationController.text.trim();

                    if (subject.isEmpty || location.isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill in all fields'),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    try {
                      await data.addScheduleItem(
                        ScheduleItem(
                          day: selectedDay,
                          time:
                              '${selectedTime.hour.toString().padLeft(2, '0')}:'
                              '${selectedTime.minute.toString().padLeft(2, '0')}',
                          subject: subject,
                          location: location,
                        ),
                      );

                      if (!mounted) return;

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Schedule item added successfully'),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    subjectController.dispose();
    locationController.dispose();
  }

  Future<void> _deleteScheduleItem(ScheduleItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Schedule Item'),
        content: const Text(
          'Are you sure you want to delete this schedule item?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await data.deleteScheduleItem(item);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule item deleted')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: data,
      builder: (context, child) {
        final schedule = [...data.schedule];

        schedule.sort((a, b) {
          final dayCompare = days.indexOf(a.day).compareTo(days.indexOf(b.day));

          if (dayCompare != 0) return dayCompare;

          return a.time.compareTo(b.time);
        });

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Study Schedule',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                onPressed: data.loadSchedule,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: data.isLoadingSchedule
              ? const Center(child: CircularProgressIndicator())
              : data.scheduleError != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(data.scheduleError!),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: data.loadSchedule,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : schedule.isEmpty
                      ? const Center(
                          child: Text(
                            'No schedule items yet.\nAdd your first class!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            for (final day in days)
                              if (schedule.any((item) => item.day == day)) ...[
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 12,
                                    bottom: 8,
                                  ),
                                  child: Text(
                                    day,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.purple,
                                    ),
                                  ),
                                ),
                                for (final item in schedule.where(
                                  (item) => item.day == day,
                                ))
                                  Card(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: ListTile(
                                      leading: const CircleAvatar(
                                        backgroundColor: AppColors.lightPurple,
                                        child: Icon(
                                          Icons.menu_book,
                                          color: AppColors.purple,
                                        ),
                                      ),
                                      title: Text(
                                        item.subject,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${item.time}  •  ${item.location}',
                                      ),
                                      trailing: IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: () =>
                                            _deleteScheduleItem(item),
                                      ),
                                    ),
                                  ),
                              ],
                          ],
                        ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addScheduleItem,
            backgroundColor: AppColors.purple,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Add Class'),
          ),
          bottomNavigationBar: const AppBottomNav(selectedIndex: 3),
        );
      },
    );
  }
}
