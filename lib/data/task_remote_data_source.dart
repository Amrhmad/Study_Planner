import '../models/task_model.dart';
import '../services/api_service.dart';

class TaskRemoteDataSource {
  TaskRemoteDataSource({ApiService? apiService});

  // Get all tasks
  Future<List<TaskModel>> getTasks() async {
    final response = await ApiService.getTasks();

    return response.map((task) => TaskModel.fromJson(task)).toList();
  }

  // Add a new task
  Future<TaskModel> addTask(TaskModel task) async {
    final DateTime? dueDate = task.dueDate;

    String? formattedDate;

    if (dueDate != null) {
      formattedDate = '${dueDate.year.toString().padLeft(4, '0')}-'
          '${dueDate.month.toString().padLeft(2, '0')}-'
          '${dueDate.day.toString().padLeft(2, '0')}';
    }

    await ApiService.addTask(
      title: task.title,
      subject: task.subject,
      priority: task.priority,
      dueDate: formattedDate,
    );

    return task;
  }

  // Update an existing task
  Future<void> updateTask(TaskModel task) async {
    if (task.id == null) {
      throw Exception('Task ID is missing.');
    }

    String? formattedDate;

    if (task.dueDate != null) {
      formattedDate = '${task.dueDate!.year.toString().padLeft(4, '0')}-'
          '${task.dueDate!.month.toString().padLeft(2, '0')}-'
          '${task.dueDate!.day.toString().padLeft(2, '0')}';
    }

    await ApiService.updateTask(
      id: task.id!,
      title: task.title,
      subject: task.subject,
      priority: task.priority,
      dueDate: formattedDate,
      done: task.done,
    );
  }

  // Delete a task
  Future<void> deleteTask(int id) async {
    await ApiService.deleteTask(id);
  }
}
