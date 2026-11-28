import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/notes/note_controller.dart';
import '../../features/notes/note_rich_text.dart';
import '../../features/schedules/schedules_controller.dart';
import '../../features/subjects/subject_controller.dart';
import '../../features/subjects/subject_model.dart';
import '../../features/tasks/tasks_controller.dart';

/// Secciones que se pueden incluir en el resumen compartido.
enum ShareSection { subjects, schedule, pendingTasks, pinnedNotes }

extension ShareSectionLabel on ShareSection {
  String get label => switch (this) {
    ShareSection.subjects => 'Materias',
    ShareSection.schedule => 'Horario semanal',
    ShareSection.pendingTasks => 'Tareas pendientes',
    ShareSection.pinnedNotes => 'Notas importantes',
  };

  IconData get icon => switch (this) {
    ShareSection.subjects => Icons.book_rounded,
    ShareSection.schedule => Icons.calendar_month_rounded,
    ShareSection.pendingTasks => Icons.task_alt_rounded,
    ShareSection.pinnedNotes => Icons.push_pin_rounded,
  };
}

/// Genera un resumen en texto legible (con el formato *negrita* que
/// entienden WhatsApp y Telegram) y abre el menú nativo de compartir.
class ShareSummaryService {
  final SubjectController subjectController;
  final ScheduleController scheduleController;
  final TaskController taskController;
  final NoteController noteController;

  ShareSummaryService({
    required this.subjectController,
    required this.scheduleController,
    required this.taskController,
    required this.noteController,
  });

  static const _dayNames = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _date(DateTime d) => '${_two(d.day)}/${_two(d.month)}';
  static String _time(TimeOfDay t) => '${_two(t.hour)}:${_two(t.minute)}';

  SubjectModel? _subjectByName(String name) {
    final key = name.trim().toLowerCase();
    for (final s in subjectController.subjects) {
      if (s.name.trim().toLowerCase() == key) return s;
    }
    return null;
  }

  String? _subjectNameById(String id) {
    for (final s in subjectController.subjects) {
      if (s.id == id) return s.name;
    }
    return null;
  }

  String buildSummary(Set<ShareSection> sections) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sb = StringBuffer()
      ..writeln('📚 *Sked & Task · Mi resumen*')
      ..writeln('_Generado el ${_date(now)}/${now.year}_');

    if (sections.contains(ShareSection.subjects)) {
      final subjects = subjectController.subjects;
      sb
        ..writeln()
        ..writeln('*📖 Materias (${subjects.length})*');
      if (subjects.isEmpty) {
        sb.writeln('Sin materias registradas.');
      }
      for (final s in subjects) {
        sb.writeln(
          s.teacher.isNotEmpty ? '• ${s.name} · ${s.teacher}' : '• ${s.name}',
        );
      }
    }

    if (sections.contains(ShareSection.schedule)) {
      final schedules = [...scheduleController.schedules]
        ..sort((a, b) {
          final byDay = a.dayOfWeek.compareTo(b.dayOfWeek);
          if (byDay != 0) return byDay;
          return (a.startTime.hour * 60 + a.startTime.minute).compareTo(
            b.startTime.hour * 60 + b.startTime.minute,
          );
        });
      sb
        ..writeln()
        ..writeln('*🗓️ Horario semanal*');
      if (schedules.isEmpty) {
        sb.writeln('Sin clases registradas.');
      }
      int? currentDay;
      for (final c in schedules) {
        if (c.dayOfWeek != currentDay) {
          currentDay = c.dayOfWeek;
          final dayIndex = (c.dayOfWeek - 1).clamp(0, 6);
          sb.writeln('_${_dayNames[dayIndex]}_');
        }
        final name = _subjectByName(c.subjectId)?.name ?? c.subjectId;
        final room = c.classroom.isNotEmpty ? ' · ${c.classroom}' : '';
        sb.writeln('  ${_time(c.startTime)}–${_time(c.endTime)} · $name$room');
      }
    }

    if (sections.contains(ShareSection.pendingTasks)) {
      final pending = taskController.tasks.where((t) => !t.isCompleted).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      sb
        ..writeln()
        ..writeln('*✅ Tareas pendientes (${pending.length})*');
      if (pending.isEmpty) {
        sb.writeln('¡Todo al día! 🎉');
      }
      for (final t in pending) {
        final due = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
        final diff = due.difference(today).inDays;
        final when = diff < 0
            ? '⚠️ vencida ${_date(due)}'
            : diff == 0
            ? 'hoy'
            : diff == 1
            ? 'mañana'
            : _date(due);
        final subject = t.subjectId.isNotEmpty ? ' (${t.subjectId})' : '';
        sb.writeln('• ${t.title}$subject · $when');
      }
    }

    if (sections.contains(ShareSection.pinnedNotes)) {
      final pinned = noteController.notes.where((n) => n.isPinned).toList();
      sb
        ..writeln()
        ..writeln('*📌 Notas importantes (${pinned.length})*');
      if (pinned.isEmpty) {
        sb.writeln('Sin notas marcadas como importantes.');
      }
      for (final n in pinned) {
        final subject = _subjectNameById(n.subjectId);
        sb.writeln(
          subject != null ? '• *${n.title}* ($subject)' : '• *${n.title}*',
        );
        final content = noteToPlainText(n.content).trim();
        if (content.isNotEmpty) {
          for (final line in content.split('\n')) {
            sb.writeln('   $line');
          }
        }
      }
    }

    return sb.toString().trimRight();
  }

  Future<void> share(BuildContext context, String text) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: 'Resumen Sked & Task',
        sharePositionOrigin: box != null
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
      ),
    );
  }
}
