import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../features/schedules/schedules_controller.dart';
import '../../features/schedules/schedules_model.dart';
import '../../features/tasks/tasks_controller.dart';
import '../../features/tasks/tasks_model.dart';

/// Tono del recordatorio. En Android cada tono usa su propio canal, porque
/// el sonido de un canal no se puede cambiar una vez creado.
enum ReminderTone { sound, vibrate, silent }

extension ReminderToneInfo on ReminderTone {
  String get label => switch (this) {
    ReminderTone.sound => 'Sonido del sistema',
    ReminderTone.vibrate => 'Solo vibración',
    ReminderTone.silent => 'Silencioso',
  };

  String get description => switch (this) {
    ReminderTone.sound => 'Usa el tono de notificación de tu teléfono',
    ReminderTone.vibrate => 'Vibra sin reproducir sonido',
    ReminderTone.silent => 'Aparece en la bandeja sin sonar ni vibrar',
  };

  IconData get icon => switch (this) {
    ReminderTone.sound => Icons.volume_up_rounded,
    ReminderTone.vibrate => Icons.vibration_rounded,
    ReminderTone.silent => Icons.notifications_off_rounded,
  };

  String get _channelId => 'sked_task_recordatorios_$name';
}

/// Programa un recordatorio la tarde anterior (por defecto 6:00 PM) con las
/// tareas pendientes y las clases del día siguiente.
///
/// Se reprograma solo cuando cambian las tareas o los horarios. Las
/// preferencias se guardan aparte y no forman parte del respaldo JSON.
class ReminderService extends ChangeNotifier {
  static const _keyEnabled = 'sked_task_reminder_enabled';
  static const _keyHour = 'sked_task_reminder_hour';
  static const _keyMinute = 'sked_task_reminder_minute';
  static const _keyTone = 'sked_task_reminder_tone';

  /// Días hacia adelante que se dejan programados.
  static const int _daysAhead = 14;
  static const int _baseId = 1000;
  static const int _testId = 999;

  final TaskController taskController;
  final ScheduleController scheduleController;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _enabled = false;
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  ReminderTone _tone = ReminderTone.sound;
  bool _initialized = false;
  Timer? _debounce;

  ReminderService({
    required this.taskController,
    required this.scheduleController,
  });

  bool get enabled => _enabled;
  TimeOfDay get time => _time;
  ReminderTone get tone => _tone;

  /// Las notificaciones programadas solo están disponibles en Android e iOS.
  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_keyEnabled) ?? false;
      _time = TimeOfDay(
        hour: prefs.getInt(_keyHour) ?? 18,
        minute: prefs.getInt(_keyMinute) ?? 0,
      );
      _tone = ReminderTone.values.firstWhere(
        (t) => t.name == prefs.getString(_keyTone),
        orElse: () => ReminderTone.sound,
      );
      notifyListeners();

      if (!isSupported) return;

      await _initTimeZone();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(
            '@drawable/ic_launcher_monochrome',
          ),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _initialized = true;

      taskController.addListener(_scheduleSoon);
      scheduleController.addListener(_scheduleSoon);
      _scheduleSoon();
    } catch (e) {
      debugPrint('Error al iniciar recordatorios: $e');
    }
  }

  Future<void> _initTimeZone() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Respaldo: cualquier zona con el mismo desfase actual.
      final offset = DateTime.now().timeZoneOffset;
      final match = tz.timeZoneDatabase.locations.values.firstWhere(
        (l) => l.currentTimeZone.offset == offset,
        orElse: () => tz.UTC,
      );
      tz.setLocalLocation(match);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    taskController.removeListener(_scheduleSoon);
    scheduleController.removeListener(_scheduleSoon);
    super.dispose();
  }

  // ─── Preferencias ─────────────────────────────────────────────────────────

  /// Activa o desactiva los recordatorios. Al activarlos pide permiso al
  /// sistema; devuelve `false` si el usuario lo niega.
  Future<bool> setEnabled(bool value) async {
    if (value && !await _requestPermission()) return false;
    _enabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, value);
    await reschedule();
    return true;
  }

  Future<void> setTime(TimeOfDay value) async {
    _time = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyHour, value.hour);
    await prefs.setInt(_keyMinute, value.minute);
    await reschedule();
  }

  Future<void> setTone(ReminderTone value) async {
    _tone = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTone, value.name);
    await reschedule();
  }

  Future<bool> _requestPermission() async {
    if (!_initialized) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  // ─── Programación ─────────────────────────────────────────────────────────

  NotificationDetails _details(String body) {
    final playSound = _tone == ReminderTone.sound;
    final vibrate = _tone != ReminderTone.silent;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _tone._channelId,
        'Recordatorios · ${_tone.label}',
        channelDescription:
            'Aviso la tarde anterior con las tareas y clases del día siguiente',
        importance: _tone == ReminderTone.silent
            ? Importance.low
            : Importance.high,
        priority: _tone == ReminderTone.silent ? Priority.low : Priority.high,
        playSound: playSound,
        enableVibration: vibrate,
        styleInformation: BigTextStyleInformation(body),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: playSound,
      ),
    );
  }

  /// Agrupa cambios rápidos (p. ej. filtros de tareas) en una sola
  /// reprogramación.
  void _scheduleSoon() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), reschedule);
  }

  Future<void> reschedule() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
      if (!_enabled) return;

      final now = tz.TZDateTime.now(tz.local);
      for (var d = 0; d < _daysAhead; d++) {
        final day = tz.TZDateTime(tz.local, now.year, now.month, now.day + d);
        final fireAt = tz.TZDateTime(
          tz.local,
          day.year,
          day.month,
          day.day,
          _time.hour,
          _time.minute,
        );
        if (!fireAt.isAfter(now)) continue;

        final target = DateTime(day.year, day.month, day.day + 1);
        final content = buildReminderContent(
          target: target,
          tasks: taskController.tasks,
          schedules: scheduleController.schedules,
        );
        if (content == null) continue;

        await _plugin.zonedSchedule(
          id: _baseId + d,
          title: content.title,
          body: content.body,
          scheduledDate: fireAt,
          notificationDetails: _details(content.body),
          // Inexacto a propósito: no requiere el permiso especial de alarmas
          // exactas y el aviso puede llegar con unos minutos de diferencia.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Error al programar recordatorios: $e');
    }
  }

  /// Muestra una notificación inmediata con el tono elegido.
  Future<bool> sendTest() async {
    if (!_initialized || !await _requestPermission()) return false;
    const body = 'Así se verán tus recordatorios de la tarde anterior.';
    await _plugin.show(
      id: _testId,
      title: 'Sked & Task · Prueba',
      body: body,
      notificationDetails: _details(body),
    );
    return true;
  }
}

/// Texto de un recordatorio.
class ReminderContent {
  final String title;
  final String body;

  const ReminderContent(this.title, this.body);
}

const _dayNames = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// Construye el recordatorio para [target] (el día siguiente). Devuelve
/// `null` si ese día no hay tareas pendientes ni clases.
@visibleForTesting
ReminderContent? buildReminderContent({
  required DateTime target,
  required List<TasksModel> tasks,
  required List<ScheduleModel> schedules,
}) {
  bool sameDay(DateTime a) =>
      a.year == target.year && a.month == target.month && a.day == target.day;

  final dueTasks = tasks
      .where((t) => !t.isCompleted && sameDay(t.dueDate))
      .toList();
  final classes = schedules.where((s) => s.dayOfWeek == target.weekday).toList()
    ..sort(
      (a, b) => (a.startTime.hour * 60 + a.startTime.minute).compareTo(
        b.startTime.hour * 60 + b.startTime.minute,
      ),
    );

  if (dueTasks.isEmpty && classes.isEmpty) return null;

  final dayLabel =
      '${_dayNames[target.weekday - 1]} ${_two(target.day)}/${_two(target.month)}';
  final parts = <String>[];

  if (dueTasks.isNotEmpty) {
    final names = dueTasks.take(3).map((t) => t.title).join(', ');
    final extra = dueTasks.length > 3 ? ' y ${dueTasks.length - 3} más' : '';
    parts.add(
      dueTasks.length == 1
          ? '📝 Entregas 1 tarea: $names'
          : '📝 Entregas ${dueTasks.length} tareas: $names$extra',
    );
  }

  if (classes.isNotEmpty) {
    final first = classes.first;
    final at = '${_two(first.startTime.hour)}:${_two(first.startTime.minute)}';
    parts.add(
      classes.length == 1
          ? '🏫 1 clase a las $at (${first.subjectId})'
          : '🏫 ${classes.length} clases, la primera a las $at (${first.subjectId})',
    );
  }

  return ReminderContent('Mañana, $dayLabel', parts.join('\n'));
}
