
import '../data/exam_remote_data_source.dart';
import '../models/exam_model.dart';

class ExamRepository {
  final ExamRemoteDataSource remoteDataSource;

  ExamRepository({required this.remoteDataSource});

  Future<List<ExamModel>> getExams() async {
    return await remoteDataSource.getExams();
  }

  Future<ExamModel> addExam(ExamModel exam) async {
    return await remoteDataSource.addExam(exam);
  }
}
