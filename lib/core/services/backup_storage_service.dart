import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import '../../features/notes/note_controller.dart';
import '../../features/notes/note_model.dart';
import '../../features/schedules/schedules_controller.dart';
import '../../features/schedules/schedules_model.dart';
import '../../features/subjects/subject_controller.dart';
import '../../features/subjects/subject_model.dart';
import '../../features/tasks/tasks_controller.dart';
import '../../features/tasks/tasks_model.dart';

/// Servicio centralizado de persistencia local en SharedPreferences,
/// exportación/importación de respaldos en formato JSON y reinicio de ciclo.
class BackupStorageService {
  static const String _keySubjects = 'sked_task_subjects';
  static const String _keySchedules = 'sked_task_schedules';
  static const String _keyTasks = 'sked_task_tasks';
  static const String _keyNoteFolders = 'sked_task_note_folders';
  static const String _keyNotes = 'sked_task_notes';

  bool _isSyncing = false;

  late final SubjectController _subjectController;
  late final ScheduleController _scheduleController;
  late final TaskController _taskController;
  late final NoteController _noteController;

  /// Vincula los controladores de la aplicación y escucha sus cambios
  /// para guardarlos automáticamente en SharedPreferences.
  void attachControllers({
    required SubjectController subjectController,
    required ScheduleController scheduleController,
    required TaskController taskController,
    required NoteController noteController,
  }) {
    _subjectController = subjectController;
    _scheduleController = scheduleController;
    _taskController = taskController;
    _noteController = noteController;

    _subjectController.addListener(_onSubjectsChanged);
    _scheduleController.addListener(_onSchedulesChanged);
    _taskController.addListener(_onTasksChanged);
    _noteController.addListener(_onNotesChanged);
  }

  void detachControllers() {
    _subjectController.removeListener(_onSubjectsChanged);
    _scheduleController.removeListener(_onSchedulesChanged);
    _taskController.removeListener(_onTasksChanged);
    _noteController.removeListener(_onNotesChanged);
  }

  // ─── Listeners de auto-guardado reactivo ───────────────────────────────────

  void _onSubjectsChanged() {
    if (_isSyncing) return;
    saveSubjectsLocally();
  }

  void _onSchedulesChanged() {
    if (_isSyncing) return;
    saveSchedulesLocally();
  }

  void _onTasksChanged() {
    if (_isSyncing) return;
    saveTasksLocally();
  }

  void _onNotesChanged() {
    if (_isSyncing) return;
    saveNotesLocally();
  }

  // ─── Guardado en SharedPreferences ────────────────────────────────────────

  Future<void> saveSubjectsLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList =
        _subjectController.subjects.map((s) => s.toJson()).toList();
    await prefs.setString(_keySubjects, jsonEncode(jsonList));
  }

  Future<void> saveSchedulesLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList =
        _scheduleController.schedules.map((s) => s.toJson()).toList();
    await prefs.setString(_keySchedules, jsonEncode(jsonList));
  }

  Future<void> saveTasksLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _taskController.tasks.map((t) => t.toJson()).toList();
    await prefs.setString(_keyTasks, jsonEncode(jsonList));
  }

  Future<void> saveNotesLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final foldersList =
        _noteController.folders.map((f) => f.toJson()).toList();
    final notesList = _noteController.notes.map((n) => n.toJson()).toList();
    await prefs.setString(_keyNoteFolders, jsonEncode(foldersList));
    await prefs.setString(_keyNotes, jsonEncode(notesList));
  }

  // ─── Carga inicial desde SharedPreferences ────────────────────────────────

  Future<void> loadAllLocally() async {
    _isSyncing = true;
    try {
      final prefs = await SharedPreferences.getInstance();

      final subjectsRaw = prefs.getString(_keySubjects);
      if (subjectsRaw != null && subjectsRaw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(subjectsRaw);
        final list = decoded
            .map((e) => SubjectModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _subjectController.setSubjects(list);
      }

      final schedulesRaw = prefs.getString(_keySchedules);
      if (schedulesRaw != null && schedulesRaw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(schedulesRaw);
        final list = decoded
            .map((e) => ScheduleModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _scheduleController.setSchedules(list);
      }

      final tasksRaw = prefs.getString(_keyTasks);
      if (tasksRaw != null && tasksRaw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(tasksRaw);
        final list = decoded
            .map((e) => TasksModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _taskController.setTasks(list);
      }

      final foldersRaw = prefs.getString(_keyNoteFolders);
      final notesRaw = prefs.getString(_keyNotes);
      List<NoteFolderModel> folders = [];
      List<NoteModel> notes = [];

      if (foldersRaw != null && foldersRaw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(foldersRaw);
        folders = decoded
            .map((e) => NoteFolderModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      if (notesRaw != null && notesRaw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(notesRaw);
        notes = decoded
            .map((e) => NoteModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      _noteController.setFoldersAndNotes(folders: folders, notes: notes);
    } catch (e) {
      debugPrint('Error al cargar datos locales: $e');
    } finally {
      _isSyncing = false;
    }
  }

  // ─── Exportar Respaldo (.json) ────────────────────────────────────────────

  String generateBackupJsonString() {
    final data = {
      'app': 'sked_task',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'subjects': _subjectController.subjects.map((s) => s.toJson()).toList(),
      'schedules':
          _scheduleController.schedules.map((s) => s.toJson()).toList(),
      'tasks': _taskController.tasks.map((t) => t.toJson()).toList(),
      'noteFolders': _noteController.folders.map((f) => f.toJson()).toList(),
      'notes': _noteController.notes.map((n) => n.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  String _generateFileName() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return 'sked_task_respaldo_$y-$m-$d.json';
  }

  Future<bool> exportBackup(BuildContext context) async {
    try {
      final jsonString = generateBackupJsonString();
      final fileName = _generateFileName();

      // Guardar el origen visual para iPad/Mac antes de operaciones asíncronas
      final box = context.findRenderObject() as RenderBox?;
      final originRect = box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : null;

      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final tempDir = await getTemporaryDirectory();
        final filePath = '${tempDir.path}/$fileName';
        final file = File(filePath);
        await file.writeAsString(jsonString);

        final xFile = XFile(
          filePath,
          mimeType: 'application/json',
          name: fileName,
        );

        await SharePlus.instance.share(
          ShareParams(
            files: [xFile],
            subject: 'Respaldo Sked & Task',
            sharePositionOrigin: originRect,
          ),
        );
        return true;
      } else {
        final bytes = Uint8List.fromList(utf8.encode(jsonString));
        final saveUri = await FilePicker.saveFile(
          dialogTitle: 'Guardar Respaldo de Sked & Task',
          fileName: fileName,
          bytes: bytes,
          mimeType: 'application/json',
        );

        if (saveUri == null) {
          // El usuario canceló la selección de ruta sin mostrar error
          return false;
        }

        final displayPath = saveUri.scheme == 'file'
            ? saveUri.toFilePath()
            : saveUri.toString();

        if (context.mounted) {
          toastification.show(
            context: context,
            type: ToastificationType.success,
            style: ToastificationStyle.flat,
            title: const Text('Respaldo exportado exitosamente'),
            description: Text(displayPath),
            autoCloseDuration: const Duration(seconds: 4),
          );
        }
        return true;
      }
    } catch (e) {
      if (context.mounted) {
        toastification.show(
          context: context,
          type: ToastificationType.error,
          style: ToastificationStyle.flat,
          title: const Text('Error al exportar respaldo'),
          description: Text('$e'),
          autoCloseDuration: const Duration(seconds: 4),
        );
      }
      return false;
    }
  }

  // ─── Importar Respaldo (.json) ────────────────────────────────────────────

  Future<bool> importBackup(BuildContext context) async {
    try {
      final pickedFiles = await FilePicker.pickFiles(
        dialogTitle: 'Seleccionar respaldo (.json)',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (pickedFiles.isEmpty) {
        return false;
      }

      final content = await pickedFiles.first.xFile.readAsString();

      if (content.trim().isEmpty) {
        throw Exception('El archivo seleccionado está vacío.');
      }

      final Map<String, dynamic> data = jsonDecode(content);

      if (data['app'] != 'sked_task') {
        throw Exception(
          'El archivo no es un respaldo válido de Sked & Task.',
        );
      }

      _isSyncing = true;
      try {
        final subjectsData = (data['subjects'] as List<dynamic>?) ?? [];
        final subjects = subjectsData
            .map((e) => SubjectModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _subjectController.setSubjects(subjects);

        final schedulesData = (data['schedules'] as List<dynamic>?) ?? [];
        final schedules = schedulesData
            .map((e) => ScheduleModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _scheduleController.setSchedules(schedules);

        final tasksData = (data['tasks'] as List<dynamic>?) ?? [];
        final tasks = tasksData
            .map((e) => TasksModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _taskController.setTasks(tasks);

        final foldersData = (data['noteFolders'] as List<dynamic>?) ?? [];
        final folders = foldersData
            .map((e) => NoteFolderModel.fromJson(e as Map<String, dynamic>))
            .toList();

        final notesData = (data['notes'] as List<dynamic>?) ?? [];
        final notes = notesData
            .map((e) => NoteModel.fromJson(e as Map<String, dynamic>))
            .toList();

        _noteController.setFoldersAndNotes(folders: folders, notes: notes);

        await saveSubjectsLocally();
        await saveSchedulesLocally();
        await saveTasksLocally();
        await saveNotesLocally();
      } finally {
        _isSyncing = false;
      }

      if (context.mounted) {
        toastification.show(
          context: context,
          type: ToastificationType.success,
          style: ToastificationStyle.flat,
          title: const Text('Respaldo restaurado con éxito'),
          description: const Text(
            'Se han recuperado todas tus materias, horarios, tareas y notas.',
          ),
          autoCloseDuration: const Duration(seconds: 4),
        );
      }
      return true;
    } catch (e) {
      if (context.mounted) {
        toastification.show(
          context: context,
          type: ToastificationType.error,
          style: ToastificationStyle.flat,
          title: const Text('Error al importar respaldo'),
          description: Text('$e'),
          autoCloseDuration: const Duration(seconds: 4),
        );
      }
      return false;
    }
  }

  // ─── Reiniciar Ciclo Escolar / Eliminar todo ───────────────────────────────

  Future<void> clearAllData() async {
    _isSyncing = true;
    try {
      _subjectController.clear();
      _scheduleController.clear();
      _taskController.clear();
      _noteController.clear();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keySubjects);
      await prefs.remove(_keySchedules);
      await prefs.remove(_keyTasks);
      await prefs.remove(_keyNoteFolders);
      await prefs.remove(_keyNotes);
    } finally {
      _isSyncing = false;
    }
  }
}
