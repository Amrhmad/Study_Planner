
class TaskModel {
  final int? id;
  final int? userId;
  final String title;
  final String subject;
  final String priority;
  final DateTime? dueDate;
  final bool done;

  TaskModel({
    this.id,
    this.userId,
    required this.title,
    required this.subject,
    required this.priority,
    this.dueDate,
    this.done = false,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      subject: json['subject'],
      priority: json['priority'],
      dueDate: json['due_date'] == null
          ? null
          : DateTime.parse(json['due_date']),
      done: json['done'] == true || json['done'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'subject': subject,
      'priority': priority,
      'due_date': dueDate?.toIso8601String(),
      'done': done,
    };
  }
}
