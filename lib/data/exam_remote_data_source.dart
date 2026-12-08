
import '../models/exam_model.dart';
import '../services/api_service.dart';

class ExamRemoteDataSource {
  final ApiService apiService;

  ExamRemoteDataSource({required this.apiService});

  // Get all exams
  Future<List<ExamModel>> getExams() async {
    final response = await apiService.get('exams');

    return (response as List)
        .map((exam) => ExamModel.fromJson(exam))
        .toList();
  }

  // Add a new exam
  Future<ExamModel> addExam(ExamModel exam) async {
    final response = await apiService.post(
      'exams',
      exam.toJson(),
    );

    return ExamModel.fromJson(response);
  }
}
