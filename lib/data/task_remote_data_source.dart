
import '../models/task_model.dart';
import '../services/api_service.dart';

class TaskRemoteDataSource {
  final ApiService apiService;

  TaskRemoteDataSource({required this.apiService});

  // Get all tasks
  Future<List<TaskModel>> getTasks() async {
    final response = await apiService.get('tasks');

    return (response as List)
        .map((task) => TaskModel.fromJson(task))
        .toList();
  }

  // Add a new task
  Future<TaskModel> addTask(TaskModel task) async {
    final response = await apiService.post(
      'tasks',
      task.toJson(),
    );

    return TaskModel.fromJson(response);
  }
}
