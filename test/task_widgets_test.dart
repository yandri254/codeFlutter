import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

class _ErrorRepository implements TaskRepository {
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
  testWidgets('formulario pide un título', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));
    await tester.tap(find.text('Guardar borrador'));
    await tester.pump();
    expect(find.text('Ingresa un título para la tarea.'), findsOneWidget);
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
  });

  testWidgets('lista muestra error cuando falla la carga', (tester) async {
    final model = TasksViewModel(_ErrorRepository());
    await model.loadTasks();
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
  });
}
