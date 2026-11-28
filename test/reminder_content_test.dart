import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sked_task/core/services/reminder_service.dart';
import 'package:sked_task/features/schedules/schedules_model.dart';
import 'package:sked_task/features/tasks/tasks_model.dart';

void main() {
  // Viernes 27/11/2026
  final target = DateTime(2026, 11, 27);

  TasksModel task(String title, DateTime due, {bool done = false}) =>
      TasksModel(
        id: title,
        title: title,
        description: '',
        dueDate: due,
        isCompleted: done,
        subjectId: 'Cálculo',
      );

  ScheduleModel clase(int day, int hour) => ScheduleModel(
    id: '$day-$hour',
    subjectId: 'Física',
    dayOfWeek: day,
    startTime: TimeOfDay(hour: hour, minute: 0),
    endTime: TimeOfDay(hour: hour + 1, minute: 0),
    classroom: '',
    teacher: '',
  );

  test('sin tareas ni clases no hay recordatorio', () {
    expect(
      buildReminderContent(target: target, tasks: [], schedules: []),
      isNull,
    );
  });

  test('incluye tareas pendientes del día y la primera clase', () {
    final content = buildReminderContent(
      target: target,
      tasks: [
        task('Ensayo', DateTime(2026, 11, 27, 23, 59)),
        task('Hecha', DateTime(2026, 11, 27), done: true),
        task('Otro día', DateTime(2026, 11, 28)),
      ],
      schedules: [clase(DateTime.friday, 9), clase(DateTime.friday, 7)],
    )!;
    expect(content.title, 'Mañana, viernes 27/11');
    expect(content.body, contains('Entregas 1 tarea: Ensayo'));
    expect(content.body, contains('2 clases, la primera a las 07:00 (Física)'));
    expect(content.body, isNot(contains('Hecha')));
  });

  test('resume cuando hay más de 3 tareas', () {
    final content = buildReminderContent(
      target: target,
      tasks: [for (var i = 1; i <= 5; i++) task('T$i', target)],
      schedules: [],
    )!;
    expect(content.body, contains('5 tareas: T1, T2, T3 y 2 más'));
  });
}
