import 'package:flutter/material.dart';
import 'schedules_model.dart';

class ScheduleController extends ChangeNotifier {
  final List<ScheduleModel> _schedules = [];

  List<ScheduleModel> get schedules => List.unmodifiable(_schedules);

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
}