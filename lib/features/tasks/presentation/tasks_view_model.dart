import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

class TasksViewModel extends ChangeNotifier {
  TasksViewModel(this._repository);

  final TaskRepository _repository;

  List<Task> _tasks = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String query = '';
  bool onlyPending = false;

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Task> get visibleTasks => tasks.where((task) {
    final matchesText = task.title.toLowerCase().contains(
      query.trim().toLowerCase(),
    );
    final matchesState = !onlyPending || !task.isCompleted;
    return matchesText && matchesState;
  }).toList();
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isEmpty => !_isLoading && _errorMessage == null && _tasks.isEmpty;
  String? get errorMessage => _errorMessage;
  String? get error => _errorMessage;

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setOnlyPending(bool value) {
    onlyPending = value;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    onlyPending = false;
    notifyListeners();
  }

  Task? findTask(int id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getTasks();
    } on TaskFailure catch (failure) {
      _tasks = [];
      _errorMessage = failure.message;
    } catch (error) {
      _tasks = [];
      _errorMessage = 'Ocurrió un problema inesperado.';
      debugPrint('Error inesperado: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createTask(
    String title,
    String description,
    String priority,
  ) async {
    if (_isSaving) return;
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.createTask(
        title,
        description,
        priority,
      );
      _tasks = [..._tasks, created];
    } on TaskFailure catch (failure) {
      _errorMessage = failure.message;
      rethrow;
    } catch (error) {
      _errorMessage = 'No se pudo crear la tarea.';
      debugPrint('Error inesperado al crear tarea: $error');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> toggleCompleted(int id) async {
    final current = findTask(id);
    if (current == null) return;
    await updateTask(current.copyWith(isCompleted: !current.isCompleted));
  }

  Future<void> updateTask(Task task) async {
    if (_isSaving) return;
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.updateTask(task);
      _tasks = _tasks.map((item) => item.id == task.id ? task : item).toList();
    } on TaskFailure catch (failure) {
      _errorMessage = failure.message;
      rethrow;
    } catch (error) {
      _errorMessage = 'No se pudo actualizar la tarea.';
      debugPrint('Error inesperado al actualizar tarea: $error');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    if (_isSaving) return;
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteTask(id);
      _tasks = _tasks.where((item) => item.id != id).toList();
    } on TaskFailure catch (failure) {
      _errorMessage = failure.message;
      rethrow;
    } catch (error) {
      _errorMessage = 'No se pudo eliminar la tarea.';
      debugPrint('Error inesperado al eliminar tarea: $error');
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
