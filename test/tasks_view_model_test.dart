import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

class _FailingTaskRepository implements TaskRepository {
  @override
  Future<List<Task>> getTasks() async {
    throw const TaskFailure('Revisa tu conexión a internet.');
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    throw const TaskFailure('No se pudo crear la tarea.');
  }

  @override
  Future<void> save(Task task) async {
    throw const TaskFailure('No se pudo guardar la tarea.');
  }

  @override
  Future<void> updateTask(Task task) async {
    throw const TaskFailure('No se pudo actualizar la tarea.');
  }

  @override
  Future<void> deleteTask(int id) async {
    throw const TaskFailure('No se pudo eliminar la tarea.');
  }
}

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('muestra errorMessage cuando getTasks lanza una excepción', () async {
    final model = TasksViewModel(_FailingTaskRepository());
    await model.loadTasks();
    expect(model.tasks, isEmpty);
    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, 'Revisa tu conexión a internet.');
  });
}
