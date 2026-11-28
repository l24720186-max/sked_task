import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sked_task/core/services/backup_storage_service.dart';

void main() {
  Map<String, dynamic> validBackup() => {
    'app': 'sked_task',
    'version': 1,
    'exportedAt': '2026-11-20T10:00:00.000',
    'subjects': [
      {'id': '1', 'name': 'Cálculo', 'color': 0xFF2196F3, 'icon': 0xe0ef},
    ],
    'schedules': [],
    'tasks': [
      {
        'id': 't1',
        'title': 'Ejercicios',
        'dueDate': '2026-11-27T00:00:00.000',
        'subjectId': 'Cálculo',
      },
    ],
    'noteFolders': [],
    'notes': [],
  };

  test('acepta un respaldo válido', () {
    final data = BackupStorageService.parseBackup(jsonEncode(validBackup()));
    expect(data.subjects.single.name, 'Cálculo');
    expect(data.tasks.single.title, 'Ejercicios');
    expect(data.exportedAt, DateTime(2026, 11, 20, 10));
  });

  test('rechaza JSON dañado', () {
    expect(
      () => BackupStorageService.parseBackup('{"app": "sked_task", '),
      throwsA(isA<FormatException>()),
    );
  });

  test('rechaza archivos de otra app', () {
    expect(
      () => BackupStorageService.parseBackup(jsonEncode({'app': 'otra'})),
      throwsA(isA<FormatException>()),
    );
  });

  test('rechaza un registro incompleto sin aplicar nada', () {
    final backup = validBackup();
    (backup['tasks'] as List).add({'id': 't2'}); // sin título ni fecha
    expect(
      () => BackupStorageService.parseBackup(jsonEncode(backup)),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('registro 2 de "Tareas"'),
        ),
      ),
    );
  });
}
