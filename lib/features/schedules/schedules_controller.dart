import 'package:flutter/material.dart';
import 'schedules_model.dart';

class ScheduleController extends ChangeNotifier {
  final List<ScheduleModel> _schedules = [];

  List<ScheduleModel> get schedules => List.unmodifiable(_schedules);

  /// Totales globales de asistencias y faltas
  int get totalAttendedCount =>
      _schedules.fold(0, (sum, s) => sum + s.attendedCount);

  int get totalMissedCount =>
      _schedules.fold(0, (sum, s) => sum + s.missedCount);

  int get totalSessionsCount => totalAttendedCount + totalMissedCount;

  double get overallAttendancePercentage => totalSessionsCount == 0
      ? 0.0
      : (totalAttendedCount / totalSessionsCount) * 100.0;

  /// Registra una asistencia para un bloque de horario
  void incrementAttendance(String scheduleId) {
    final index = _schedules.indexWhere((s) => s.id == scheduleId);
    if (index != -1) {
      final s = _schedules[index];
      _schedules[index] = s.copyWith(attendedCount: s.attendedCount + 1);
      notifyListeners();
    }
  }

  /// Registra una falta para un bloque de horario
  void incrementAbsence(String scheduleId) {
    final index = _schedules.indexWhere((s) => s.id == scheduleId);
    if (index != -1) {
      final s = _schedules[index];
      _schedules[index] = s.copyWith(missedCount: s.missedCount + 1);
      notifyListeners();
    }
  }

  /// Actualiza manualmente los contadores de asistencia y falta
  void updateAttendanceCounts(String scheduleId,
      {required int attended, required int missed}) {
    final index = _schedules.indexWhere((s) => s.id == scheduleId);
    if (index != -1) {
      _schedules[index] = _schedules[index].copyWith(
        attendedCount: attended >= 0 ? attended : 0,
        missedCount: missed >= 0 ? missed : 0,
      );
      notifyListeners();
    }
  }

  /// Reinicia los contadores de asistencia para un bloque
  void resetAttendance(String scheduleId) {
    updateAttendanceCounts(scheduleId, attended: 0, missed: 0);
  }

  /// Obtiene las clases ordenadas cronológicamente para un día específico
  List<ScheduleModel> getSchedulesForDay(int dayOfWeek) {
    return _schedules.where((s) => s.dayOfWeek == dayOfWeek).toList()
      ..sort((a, b) {
        final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
        final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
        return aMinutes.compareTo(bMinutes);
      });
  }

  void addSchedule(ScheduleModel schedule) {
    _schedules.add(schedule);
    notifyListeners();
  }

  void addSchedules(List<ScheduleModel> newSchedules) {
    _schedules.addAll(newSchedules);
    notifyListeners();
  }

  void updateSchedule(ScheduleModel updatedSchedule) {
    final index = _schedules.indexWhere((s) => s.id == updatedSchedule.id);
    if (index != -1) {
      _schedules[index] = updatedSchedule;
      notifyListeners();
    }
  }

  void deleteSchedule(String id) {
    _schedules.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void setSchedules(List<ScheduleModel> newSchedules) {
    _schedules.clear();
    _schedules.addAll(newSchedules);
    notifyListeners();
  }

  void clear() {
    _schedules.clear();
    notifyListeners();
  }
}