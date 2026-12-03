import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  bool _isBackupInProgress = false;

  bool get isBackupInProgress => _isBackupInProgress;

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
    final jsonList = _subjectController.subjects
        .map((s) => s.toJson())
        .toList();
    await prefs.setString(_keySubjects, jsonEncode(jsonList));
  }

  Future<void> saveSchedulesLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _scheduleController.schedules
        .map((s) => s.toJson())
        .toList();
    await prefs.setString(_keySchedules, jsonEncode(jsonList));
  }

  Future<void> saveTasksLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _taskController.tasks.map((t) => t.toJson()).toList();
    await prefs.setString(_keyTasks, jsonEncode(jsonList));
  }

  Future<void> saveNotesLocally() async {
    final prefs = await SharedPreferences.getInstance();
    final foldersList = _noteController.folders.map((f) => f.toJson()).toList();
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
      'schedules': _scheduleController.schedules
          .map((s) => s.toJson())
          .toList(),
      'tasks': _taskController.tasks.map((t) => t.toJson()).toList(),
      'noteFolders': _noteController.folders.map((f) => f.toJson()).toList(),
      'notes': _noteController.notes.map((n) => n.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  String _generateFileName() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final date = '${now.year}${two(now.month)}${two(now.day)}';
    return 'sked_task_backup_${date}_${two(now.hour)}${two(now.minute)}.json';
  }

  bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Rect? _safeOriginRect(BuildContext context) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize ||
        renderObject.size.isEmpty) {
      return null;
    }
    return renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }

  void _showToast(
    BuildContext targetContext, {
    required ToastificationType type,
    required String title,
    String? description,
    Duration duration = const Duration(seconds: 4),
  }) {
    toastification.show(
      context: targetContext,
      type: type,
      style: ToastificationStyle.flat,
      title: Text(title),
      description: description != null ? Text(description) : null,
      autoCloseDuration: duration,
    );
  }

  void _showMountedToast(
    BuildContext? primaryContext,
    BuildContext? fallbackContext, {
    required ToastificationType type,
    required String title,
    String? description,
    Duration duration = const Duration(seconds: 4),
  }) {
    if (primaryContext != null && primaryContext.mounted) {
      _showToast(
        primaryContext,
        type: type,
        title: title,
        description: description,
        duration: duration,
      );
      return;
    }
    if (fallbackContext != null && fallbackContext.mounted) {
      _showToast(
        fallbackContext,
        type: type,
        title: title,
        description: description,
        duration: duration,
      );
    }
  }

  String _formatPlatformError(Object error) {
    if (error is FormatException) return error.message;
    if (error is PlatformException) {
      switch (error.code) {
        case 'already_active':
        case 'multiple_request':
          return 'Ya hay una operación de archivos en curso. Espera un momento e inténtalo de nuevo.';
        case 'explorer_not_found':
          return 'No se encontró una aplicación de archivos compatible en este dispositivo.';
        default:
          return error.message?.isNotEmpty == true
              ? error.message!
              : 'Error del sistema (${error.code}).';
      }
    }
    return '$error';
  }

  /// Exporta el respaldo completo.
  ///
  /// * [viaShareSheet] = false: abre el diálogo "Guardar como" del sistema. En
  ///   el celular permite elegir una carpeta del dispositivo (p. ej. Descargas).
  /// * [viaShareSheet] = true (solo móvil): crea el .json en el directorio
  ///   temporal y abre el menú de compartir (Drive, correo, WhatsApp…).
  Future<bool> exportBackup(
    BuildContext context, {
    BuildContext? feedbackContext,
    bool viaShareSheet = false,
  }) async {
    if (_isBackupInProgress) return false;
    _isBackupInProgress = true;

    try {
      final jsonString = generateBackupJsonString();
      final fileName = _generateFileName();

      // Guardar el origen visual para iPad/Mac antes de operaciones asíncronas.
      final originRect = _safeOriginRect(context);

      if (viaShareSheet && _isMobile) {
        final tempDir = await getTemporaryDirectory();
        final shareDir = Directory(
          '${tempDir.path}${Platform.pathSeparator}backup_share',
        );
        if (await shareDir.exists()) {
          await for (final entity in shareDir.list()) {
            if (entity is File && entity.path.endsWith('.json')) {
              try {
                await entity.delete();
              } catch (_) {}
            }
          }
        } else {
          await shareDir.create(recursive: true);
        }

        final filePath = '${shareDir.path}${Platform.pathSeparator}$fileName';
        final file = File(filePath);
        await file.writeAsString(jsonString, flush: true);

        // En Android muchas apps (WhatsApp, correo) rechazan 'application/json'
        // en ACTION_SEND; 'application/octet-stream' permite adjuntarlo como
        // documento conservando la extensión .json del archivo.
        final shareMimeType = Platform.isAndroid
            ? 'application/octet-stream'
            : 'application/json';

        final xFile = XFile(
          filePath,
          mimeType: shareMimeType,
          name: fileName,
        );

        final shareResult = await SharePlus.instance.share(
          ShareParams(
            files: [xFile],
            title: 'Respaldo Sked Task',
            subject: 'Respaldo Sked Task',
            sharePositionOrigin: originRect,
          ),
        );

        if (shareResult.status == ShareResultStatus.dismissed) {
          return false;
        }
        if (shareResult.status == ShareResultStatus.unavailable) {
          _showMountedToast(
            context.mounted ? context : null,
            feedbackContext != null && feedbackContext.mounted
                ? feedbackContext
                : null,
            type: ToastificationType.warning,
            title: 'No se pudo abrir el menú de compartir',
            description:
                'Comprueba que tengas Drive, correo u otra app compatible e inténtalo de nuevo.',
            duration: const Duration(seconds: 5),
          );
          return false;
        }

        _showMountedToast(
          context.mounted ? context : null,
          feedbackContext != null && feedbackContext.mounted
              ? feedbackContext
              : null,
          type: ToastificationType.success,
          title: 'Respaldo listo para compartir',
          description: fileName,
        );
        return true;
      }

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
          : 'Guardado en la ubicación seleccionada';

      _showMountedToast(
        context.mounted ? context : null,
        feedbackContext != null && feedbackContext.mounted
            ? feedbackContext
            : null,
        type: ToastificationType.success,
        title: 'Respaldo exportado exitosamente',
        description: displayPath,
      );
      return true;
    } catch (e) {
      _showMountedToast(
        context.mounted ? context : null,
        feedbackContext != null && feedbackContext.mounted
            ? feedbackContext
            : null,
        type: ToastificationType.error,
        title: 'Error al exportar respaldo',
        description: _formatPlatformError(e),
        duration: const Duration(seconds: 5),
      );
      return false;
    } finally {
      _isBackupInProgress = false;
    }
  }

  // ─── Importar Respaldo (.json) ────────────────────────────────────────────

  /// Valida y convierte el contenido de un respaldo. No modifica ningún
  /// controlador: si algo está corrupto se lanza [FormatException] y los
  /// datos actuales quedan intactos.
  static BackupData parseBackup(String content) {
    if (content.trim().isEmpty) {
      throw const FormatException('El archivo seleccionado está vacío.');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(content);
    } on FormatException {
      throw const FormatException(
        'El archivo no es un JSON válido o está dañado.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'El archivo no tiene el formato de un respaldo de Sked & Task.',
      );
    }
    if (decoded['app'] != 'sked_task') {
      throw const FormatException(
        'El archivo no es un respaldo válido de Sked & Task.',
      );
    }
    final version = decoded['version'];
    if (version is int && version > 1) {
      throw const FormatException(
        'El respaldo proviene de una versión más reciente de la app. '
        'Actualiza Sked & Task para importarlo.',
      );
    }

    List<T> parseList<T>(
      String key,
      String label,
      T Function(Map<String, dynamic>) fromJson,
    ) {
      final raw = decoded[key];
      if (raw == null) return <T>[];
      if (raw is! List) {
        throw FormatException('La sección "$label" del respaldo está dañada.');
      }
      final result = <T>[];
      for (var i = 0; i < raw.length; i++) {
        try {
          result.add(fromJson(raw[i] as Map<String, dynamic>));
        } catch (_) {
          throw FormatException(
            'El registro ${i + 1} de "$label" está dañado o incompleto.',
          );
        }
      }
      return result;
    }

    return BackupData(
      subjects: parseList('subjects', 'Materias', SubjectModel.fromJson),
      schedules: parseList('schedules', 'Horarios', ScheduleModel.fromJson),
      tasks: parseList('tasks', 'Tareas', TasksModel.fromJson),
      folders: parseList(
        'noteFolders',
        'Carpetas de notas',
        NoteFolderModel.fromJson,
      ),
      notes: parseList('notes', 'Notas', NoteModel.fromJson),
      exportedAt: DateTime.tryParse('${decoded['exportedAt']}'),
    );
  }

  /// Abre el selector nativo de archivos (incluye Google Drive en Android e
  /// iCloud Drive en iOS) y valida el respaldo elegido. Devuelve `null` si el
  /// usuario cancela o si el archivo no es válido (mostrando el motivo).
  Future<BackupData?> pickAndValidateBackup(
    BuildContext context, {
    BuildContext? feedbackContext,
  }) async {
    if (_isBackupInProgress) return null;
    _isBackupInProgress = true;

    try {
      // En móvil varios proveedores (WhatsApp, Drive) etiquetan los .json como
      // octet-stream o text/plain, lo que los deshabilita con FileType.custom.
      final pickedFiles = await FilePicker.pickFiles(
        dialogTitle: 'Seleccionar respaldo (.json)',
        type: _isMobile ? FileType.any : FileType.custom,
        allowedExtensions: _isMobile ? null : ['json'],
      );

      if (pickedFiles.isEmpty) {
        return null;
      }

      final picked = pickedFiles.first;
      if (picked.name.isNotEmpty &&
          !picked.name.toLowerCase().endsWith('.json')) {
        throw const FormatException(
          'Selecciona un archivo de respaldo con extensión .json.',
        );
      }

      final content = await picked.xFile.readAsString();
      return parseBackup(content);
    } catch (e) {
      _showMountedToast(
        context.mounted ? context : null,
        feedbackContext != null && feedbackContext.mounted
            ? feedbackContext
            : null,
        type: ToastificationType.error,
        title: 'No se pudo importar el respaldo',
        description: _formatPlatformError(e),
        duration: const Duration(seconds: 5),
      );
      return null;
    } finally {
      _isBackupInProgress = false;
    }
  }

  /// Reemplaza los datos actuales por los de un respaldo ya validado.
  Future<void> applyBackup(BuildContext context, BackupData data) async {
    _isSyncing = true;
    try {
      _subjectController.setSubjects(data.subjects);
      _scheduleController.setSchedules(data.schedules);
      _taskController.setTasks(data.tasks);
      _noteController.setFoldersAndNotes(
        folders: data.folders,
        notes: data.notes,
      );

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

/// Contenido de un respaldo ya validado, listo para aplicarse.
class BackupData {
  final List<SubjectModel> subjects;
  final List<ScheduleModel> schedules;
  final List<TasksModel> tasks;
  final List<NoteFolderModel> folders;
  final List<NoteModel> notes;
  final DateTime? exportedAt;

  const BackupData({
    required this.subjects,
    required this.schedules,
    required this.tasks,
    required this.folders,
    required this.notes,
    this.exportedAt,
  });
}
