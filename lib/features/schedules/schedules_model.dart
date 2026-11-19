import 'package:flutter/material.dart';

class ScheduleModel {
  final String id;
  final String subjectId; // Nombre o ID de la materia ligada
  final int dayOfWeek;    // 1: Lunes, 2: Martes, ..., 7: Domingo
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String classroom; // Aula / Salón
  final String teacher;   // Docente / Profesor
  final int attendedCount;
  final int missedCount;

  ScheduleModel({
    required this.id,
    required this.subjectId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.classroom,
    required this.teacher,
    this.attendedCount = 0,
    this.missedCount = 0,
  });

  ScheduleModel copyWith({
    String? id,
    String? subjectId,
    int? dayOfWeek,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? classroom,
    String? teacher,
    int? attendedCount,
    int? missedCount,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      classroom: classroom ?? this.classroom,
      teacher: teacher ?? this.teacher,
      attendedCount: attendedCount ?? this.attendedCount,
      missedCount: missedCount ?? this.missedCount,
    );
  }

  int get totalSessions => attendedCount + missedCount;
  double get attendancePercentage =>
      totalSessions == 0 ? 0.0 : (attendedCount / totalSessions) * 100.0;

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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectId': subjectId,
      'dayOfWeek': dayOfWeek,
      'startTime': {'hour': startTime.hour, 'minute': startTime.minute},
      'endTime': {'hour': endTime.hour, 'minute': endTime.minute},
      'classroom': classroom,
      'teacher': teacher,
      'attendedCount': attendedCount,
      'missedCount': missedCount,
    };
  }

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    final startMap = json['startTime'] as Map<String, dynamic>;
    final endMap = json['endTime'] as Map<String, dynamic>;

    return ScheduleModel(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      dayOfWeek: json['dayOfWeek'] as int,
      startTime: TimeOfDay(
        hour: startMap['hour'] as int,
        minute: startMap['minute'] as int,
      ),
      endTime: TimeOfDay(
        hour: endMap['hour'] as int,
        minute: endMap['minute'] as int,
      ),
      classroom: (json['classroom'] as String?) ?? '',
      teacher: (json['teacher'] as String?) ?? '',
      attendedCount: (json['attendedCount'] as int?) ?? 0,
      missedCount: (json['missedCount'] as int?) ?? 0,
    );
  }
}
