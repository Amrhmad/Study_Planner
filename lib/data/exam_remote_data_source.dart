import '../models/exam_model.dart';
import '../services/api_service.dart';

class ExamRemoteDataSource {
  ExamRemoteDataSource({required ApiService apiService});

  // Get all exams
  Future<List<ExamModel>> getExams() async {
    final response = await ApiService.getExams();

    return response.map((exam) => ExamModel.fromJson(exam)).toList();
  }

  // Add a new exam
  Future<ExamModel> addExam(ExamModel exam) async {
    await ApiService.addExam(
      subject: exam.subject,
      date: exam.examDate,
    );

    return exam;
  }

  // Delete an exam
  Future<void> deleteExam(int id) async {
    await ApiService.deleteExam(id);
  }
}
