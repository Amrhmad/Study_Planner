
import '../data/task_remote_data_source.dart';
import '../models/task_model.dart';

class TaskRepository {
  final TaskRemoteDataSource remoteDataSource;

  TaskRepository({required this.remoteDataSource});

  Future<List<TaskModel>> getTasks() async {
    return await remoteDataSource.getTasks();
  }

  Future<TaskModel> addTask(TaskModel task) async {
    return await remoteDataSource.addTask(task);
  }
}
