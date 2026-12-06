
class ExamModel {
  final int? id;
  final int? userId;
  final String subject;
  final DateTime examDate;

  ExamModel({
    this.id,
    this.userId,
    required this.subject,
    required this.examDate,
  });

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: json['id'],
      userId: json['user_id'],
      subject: json['subject'],
      examDate: DateTime.parse(json['exam_date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'subject': subject,
      'exam_date': examDate.toIso8601String(),
    };
  }
}
