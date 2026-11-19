import 'package:flutter/material.dart';

class ScheduleModel {
  final String id;
  final String subjectId; // Nombre o ID de la materia ligada
  final int dayOfWeek;    // 1: Lunes, 2: Martes, ..., 7: Domingo
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String classroom; // Aula / Salón
  final String teacher;   // Docente / Profesor

  ScheduleModel({
    required this.id,
    required this.subjectId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.classroom,
    required this.teacher,
  });

  int get durationInMinutes {
    final start = startTime.hour * 60 + startTime.minute;
    final end = endTime.hour * 60 + endTime.minute;
    final diff = end - start;
    return diff > 0 ? diff : 60;
  }

  double get durationInHours => durationInMinutes / 60.0;

  String get formattedDuration {
    final hours = durationInMinutes ~/ 60;
    final minutes = durationInMinutes % 60;
    if (hours > 0 && minutes > 0) return '${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h';
    return '${minutes}m';
  }

  String formatTimeRange(BuildContext context) {
    final start = startTime.format(context);
    final end = endTime.format(context);
    return '$start - $end';
  }
}