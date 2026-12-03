import 'package:dio/dio.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

class RemoteTaskRepository implements TaskRepository {
  RemoteTaskRepository(this._apiService);

  final TaskApiService _apiService;
  List<Task> _tasks = [];

  @override
  Future<List<Task>> getTasks() async {
    try {
      _tasks = await _apiService.getTasks();
      return List.unmodifiable(_tasks);
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw const TaskFailure('El servidor tardó demasiado.');
      }
      if (error.response?.statusCode != null) {
        throw TaskFailure(
          'La API respondió con HTTP ${error.response!.statusCode}.',
        );
      }
      throw const TaskFailure('Revisa tu conexión a internet.');
    } on FormatException {
      throw const TaskFailure('La API devolvió datos inesperados.');
    }
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final created = await _apiService.createTask(title);
    _tasks = [..._tasks, created];
    return created;
  }

  @override
  Future<void> save(Task task) async {
    await updateTask(task);
  }

  @override
  Future<void> updateTask(Task task) async {
    await _apiService.updateTask(task);
    _tasks = _tasks.map((item) => item.id == task.id ? task : item).toList();
  }

  @override
  Future<void> deleteTask(int id) async {
    await _apiService.deleteTask(id);
    _tasks = _tasks.where((item) => item.id != id).toList();
  }
}
