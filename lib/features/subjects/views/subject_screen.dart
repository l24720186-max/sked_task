import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/widgets/delete_confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/module_title_badge.dart';

import '../../schedules/schedules_controller.dart';
import '../../schedules/schedules_model.dart';
import '../../tasks/tasks_controller.dart';
import '../../tasks/tasks_model.dart';
import '../subject_controller.dart';
import '../subject_model.dart';

class SubjectScreen extends StatefulWidget {
  final SubjectController controller;
  final TaskController? taskController;
  final ScheduleController? scheduleController;

  const SubjectScreen({
    super.key,
    required this.controller,
    this.taskController,
    this.scheduleController,
  });

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  /// En pantallas angostas: false = lista de materias, true = resumen.
  bool _showSummary = false;

  final List<Color> _availableColors = const [
    Colors.blue,
    Colors.indigo,
    Colors.teal,
    Colors.green,
    Colors.orange,
    Colors.redAccent,
    Colors.purple,
    Colors.pink,
  ];

  final List<IconData> _availableIcons = const [
    Icons.book_rounded,
    Icons.code,
    Icons.storage,
    Icons.calculate,
    Icons.science,
    Icons.palette,
    Icons.language,
    Icons.history_edu,
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = MediaQuery.sizeOf(context).width < 720;
    // En móvil el botón flotante solo aparece en la lista de materias;
    // en pantallas anchas pasa a la barra superior para no tapar el panel.
    final showFab = isMobile && !_showSummary;

    return Scaffold(
      appBar: AppBar(
        title: const ModuleTitleBadge(
          icon: Icons.book_rounded,
          title: 'Gestión de Materias',
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          if (!isMobile)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.tonalIcon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _showSubjectDialog();
                },
                icon: const Icon(Icons.bookmark_add_rounded),
                label: const Text('Agregar Materia'),
              ),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.controller,
          if (widget.taskController != null) widget.taskController!,
          if (widget.scheduleController != null) widget.scheduleController!,
        ]),
        builder: (context, _) {
          final subjects = widget.controller.subjects;
          final tasks = widget.taskController?.tasks ?? [];
          final schedules = widget.scheduleController?.schedules ?? [];

          int linkedCount = 0;
          for (final s in subjects) {
            final hasTask = tasks.any(
              (t) =>
                  t.subjectId.trim().toLowerCase() ==
                  s.name.trim().toLowerCase(),
            );
            final hasSchedule = schedules.any(
              (sch) =>
                  sch.subjectId.trim().toLowerCase() ==
                  s.name.trim().toLowerCase(),
            );
            if (hasTask || hasSchedule) {
              linkedCount++;
            }
          }

          final Widget subjectsSection = subjects.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.menu_book_rounded,
                  title: 'Sin materias registradas',
                  subtitle: 'Agrega tus asignaturas para organizarte mejor y relacionarlas con tus tareas.',
                  buttonLabel: 'Agregar Materia',
                  buttonIcon: Icons.add_rounded,
                  onButtonPressed: () => _showSubjectDialog(),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: subjects.length,
                  itemBuilder: (context, index) {
                    final subject = subjects[index];
                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300 + (index * 50)),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.3,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: subject.color.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: subject.color.withValues(
                            alpha: 0.18,
                          ),
                          child: Icon(subject.icon, color: subject.color),
                        ),
                        title: Text(
                          subject.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          subject.teacher.isNotEmpty
                              ? '👨‍🏫 Docente: ${subject.teacher}'
                              : 'Sin docente asignado',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // BOTÓN RÁPIDO PARA CREAR TAREA DE ESTA MATERIA
                            IconButton(
                              tooltip: 'Agregar tarea a esta materia',
                              icon: Icon(
                                Icons.add_task_rounded,
                                color: subject.color,
                              ),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                _showAddTaskForSubjectDialog(subject);
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.edit_outlined,
                                color: colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                _showSubjectDialog(subjectToEdit: subject);
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                showDeleteConfirmationDialog(
                                  context: context,
                                  title: 'Eliminar materia',
                                  message:
                                      '¿Estás seguro de que deseas eliminar la materia "${subject.name}"? Esta acción no se puede deshacer.',
                                  onConfirm: () => widget.controller
                                      .deleteSubject(subject.id),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );

          final summarySection = Container(
            color: colorScheme.primaryContainer.withValues(alpha: 0.1),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.analytics_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Panel de Materias',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                SubjectSummaryCard(
                      totalSubjects: subjects.length,
                      linkedCount: linkedCount,
                      unlinkedCount: subjects.length - linkedCount,
                    )
                    .animate()
                    .fadeIn(duration: 400.ms, curve: Curves.easeOut)
                    .slideY(
                      begin: 0.1,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),
                const SizedBox(height: 16),

                SubjectActivityBarChartCard(
                      subjects: subjects,
                      tasks: tasks,
                      schedules: schedules,
                    )
                    .animate()
                    .fadeIn(
                      duration: 400.ms,
                      delay: 100.ms,
                      curve: Curves.easeOut,
                    )
                    .slideY(
                      begin: 0.1,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),
                const SizedBox(height: 16),

                SubjectEncouragementCard(
                      totalSubjects: subjects.length,
                      linkedCount: linkedCount,
                    )
                    .animate()
                    .fadeIn(
                      duration: 400.ms,
                      delay: 200.ms,
                      curve: Curves.easeOut,
                    )
                    .slideY(
                      begin: 0.1,
                      end: 0,
                      duration: 400.ms,
                      curve: Curves.easeOut,
                    ),
              ],
            ),
          );

          if (isMobile) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.list_alt_rounded),
                          label: Text('Materias'),
                        ),
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.pie_chart_rounded),
                          label: Text('Resumen'),
                        ),
                      ],
                      selected: {_showSummary},
                      showSelectedIcon: false,
                      onSelectionChanged: (sel) {
                        HapticFeedback.selectionClick();
                        setState(() => _showSummary = sel.first);
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: KeyedSubtree(
                      key: ValueKey<bool>(_showSummary),
                      child: _showSummary ? summarySection : subjectsSection,
                    ),
                  ),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: subjectsSection),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
              Expanded(flex: 1, child: summarySection),
            ],
          );
        },
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.lightImpact();
                _showSubjectDialog();
              },
              icon: const Icon(Icons.bookmark_add_rounded),
              label: const Text('Agregar Materia'),
            )
          : null,
    );
  }

  /// Diálogo para crear una tarea ligada directamente a la materia actual
  void _showAddTaskForSubjectDialog(SubjectModel subject) {
    if (widget.taskController == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El controlador de tareas no está configurado.'),
        ),
      );
      return;
    }

    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: subject.color,
                    child: Icon(subject.icon, size: 14, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Nueva tarea: ${subject.name}',
                      style: const TextStyle(fontSize: 18),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Título de la tarea',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.assignment_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Descripción (opcional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Fecha de entrega'),
                      subtitle: Text(
                        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDate = picked);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isNotEmpty) {
                      final newTask = TasksModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: title,
                        description: descriptionController.text.trim(),
                        dueDate: selectedDate,
                        isCompleted: false,
                        subjectId: subject.name, // <-- USA EL NOMBRE EXACTO
                      );

                      widget.taskController!.addTask(newTask);
                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Tarea creada para ${subject.name}'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  child: const Text('Guardar Tarea'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSubjectDialog({SubjectModel? subjectToEdit}) {
    final isEditing = subjectToEdit != null;
    final nameController = TextEditingController(
      text: subjectToEdit?.name ?? '',
    );
    final teacherController = TextEditingController(
      text: subjectToEdit?.teacher ?? '',
    );
    Color selectedColor = subjectToEdit?.color ?? _availableColors.first;
    IconData selectedIcon = subjectToEdit?.icon ?? _availableIcons.first;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(isEditing ? 'Editar Materia' : 'Nueva Materia'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la materia',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.book),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: teacherController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del docente / profesor',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Selecciona un color:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _availableColors.map((color) {
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setDialogState(() => selectedColor = color);
                          },
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: color,
                            child: selectedColor == color
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 18,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Selecciona un icono:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _availableIcons.map((icon) {
                        return ChoiceChip(
                          avatar: Icon(
                            icon,
                            size: 18,
                            color: selectedIcon == icon ? Colors.white : null,
                          ),
                          label: const SizedBox.shrink(),
                          selected: selectedIcon == icon,
                          onSelected: (selected) {
                            if (selected) {
                              HapticFeedback.selectionClick();
                              setDialogState(() => selectedIcon = icon);
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    if (nameController.text.trim().isNotEmpty) {
                      if (isEditing) {
                        widget.controller.updateSubject(
                          subjectToEdit.copyWith(
                            name: nameController.text.trim(),
                            teacher: teacherController.text.trim(),
                            color: selectedColor,
                            icon: selectedIcon,
                          ),
                        );
                      } else {
                        widget.controller.addSubject(
                          SubjectModel(
                            id: DateTime.now().millisecondsSinceEpoch
                                .toString(),
                            name: nameController.text.trim(),
                            teacher: teacherController.text.trim(),
                            color: selectedColor,
                            icon: selectedIcon,
                          ),
                        );
                      }
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: Text(isEditing ? 'Guardar' : 'Crear'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class SubjectSummaryCard extends StatelessWidget {
  final int totalSubjects;
  final int linkedCount;
  final int unlinkedCount;

  static const Color activeColor = Color(0xFF43A047);
  static const Color inactiveColor = Color(0xFFFFA726);

  const SubjectSummaryCard({
    super.key,
    required this.totalSubjects,
    required this.linkedCount,
    required this.unlinkedCount,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activePct = totalSubjects == 0
        ? 0
        : (linkedCount / totalSubjects * 100).round();
    final inactivePct = totalSubjects == 0 ? 0 : 100 - activePct;

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Resumen de Materias',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (totalSubjects == 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 48,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Agrega materias para ver su actividad.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, progress, _) {
                  return SizedBox(
                    height: 150,
                    width: 150,
                    child: CustomPaint(
                      painter: _ActivityPiePainter(
                        active: linkedCount,
                        inactive: unlinkedCount,
                        progress: progress,
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                        borderColor: Theme.of(context).cardColor,
                        labelStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(color: Colors.black26, blurRadius: 3),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildLegend(
                context,
                color: activeColor,
                label: 'Con actividad',
                count: linkedCount,
                percent: activePct,
              ),
              const SizedBox(height: 8),
              _buildLegend(
                context,
                color: inactiveColor,
                label: 'Sin actividad',
                count: unlinkedCount,
                percent: inactivePct,
              ),
              const SizedBox(height: 10),
              Text(
                'Total: $totalSubjects ${totalSubjects == 1 ? 'materia' : 'materias'}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(
    BuildContext context, {
    required Color color,
    required String label,
    required int count,
    required int percent,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            '$count · $percent%',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gráfica de pastel de dos rebanadas: con actividad vs sin actividad.
class _ActivityPiePainter extends CustomPainter {
  final int active;
  final int inactive;
  final double progress;
  final Color activeColor;
  final Color inactiveColor;
  final Color borderColor;
  final TextStyle labelStyle;

  _ActivityPiePainter({
    required this.active,
    required this.inactive,
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
    required this.borderColor,
    required this.labelStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = active + inactive;
    if (total == 0) return;

    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = -math.pi / 2;
    final fullSweep = 2 * math.pi * progress;

    final slices = [
      (value: active, color: activeColor),
      (value: inactive, color: inactiveColor),
    ];

    var angle = startAngle;
    for (final slice in slices) {
      if (slice.value == 0) continue;
      final sweep = fullSweep * slice.value / total;
      canvas.drawArc(rect, angle, sweep, true, Paint()..color = slice.color);
      angle += sweep;
    }

    // Separador entre rebanadas cuando ambas existen.
    if (active > 0 && inactive > 0) {
      final border = Paint()
        ..color = borderColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      var a = startAngle;
      for (final slice in slices) {
        canvas.drawLine(
          center,
          center + Offset(math.cos(a), math.sin(a)) * radius,
          border,
        );
        a += fullSweep * slice.value / total;
      }
    }

    // Etiquetas de porcentaje sobre cada rebanada.
    if (progress < 0.95) return;
    var labelAngle = startAngle;
    for (final slice in slices) {
      final fraction = slice.value / total;
      final sweep = 2 * math.pi * fraction;
      if (fraction >= 0.08) {
        final mid = labelAngle + sweep / 2;
        final distance = fraction == 1 ? 0.0 : radius * 0.58;
        final pos = center + Offset(math.cos(mid), math.sin(mid)) * distance;
        final tp = TextPainter(
          text: TextSpan(
            text: '${(fraction * 100).round()}%',
            style: labelStyle,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
      }
      labelAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityPiePainter old) =>
      old.active != active ||
      old.inactive != inactive ||
      old.progress != progress ||
      old.activeColor != activeColor ||
      old.inactiveColor != inactiveColor ||
      old.borderColor != borderColor;
}

class SubjectActivityBarChartCard extends StatelessWidget {
  final List<SubjectModel> subjects;
  final List<TasksModel> tasks;
  final List<ScheduleModel> schedules;

  const SubjectActivityBarChartCard({
    super.key,
    required this.subjects,
    required this.tasks,
    required this.schedules,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    int maxCount = 0;
    for (final s in subjects) {
      final tCount = tasks
          .where(
            (t) =>
                t.subjectId.trim().toLowerCase() == s.name.trim().toLowerCase(),
          )
          .length;
      final scCount = schedules
          .where(
            (sc) =>
                sc.subjectId.trim().toLowerCase() ==
                s.name.trim().toLowerCase(),
          )
          .length;
      final total = tCount + scCount;
      if (total > maxCount) maxCount = total;
    }
    final effectiveMax = maxCount == 0 ? 4 : maxCount + 1;

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Distribución de Actividades',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (subjects.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Text(
                  'No hay materias registradas para graficar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: subjects.map((subject) {
                    final tCount = tasks
                        .where(
                          (t) =>
                              t.subjectId.trim().toLowerCase() ==
                              subject.name.trim().toLowerCase(),
                        )
                        .length;
                    final scCount = schedules
                        .where(
                          (sc) =>
                              sc.subjectId.trim().toLowerCase() ==
                              subject.name.trim().toLowerCase(),
                        )
                        .length;
                    final count = tCount + scCount;
                    final double heightFactor = count / effectiveMax;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '$count',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                            height: (75 * heightFactor).clamp(6.0, 75.0),
                            width: 26,
                            decoration: BoxDecoration(
                              color: subject.color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          CircleAvatar(
                            radius: 9,
                            backgroundColor: subject.color.withValues(
                              alpha: 0.2,
                            ),
                            child: Icon(
                              subject.icon,
                              size: 11,
                              color: subject.color,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 48,
                            child: Text(
                              subject.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 9),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class SubjectEncouragementCard extends StatelessWidget {
  final int totalSubjects;
  final int linkedCount;

  const SubjectEncouragementCard({
    super.key,
    required this.totalSubjects,
    required this.linkedCount,
  });

  @override
  Widget build(BuildContext context) {
    String title = '¡A organizar!';
    String message = 'Registra tus asignaturas y vincúlales tareas u horarios.';
    IconData icon = Icons.lightbulb_outline_rounded;
    Color iconColor = Theme.of(context).colorScheme.primary;

    if (totalSubjects == 0) {
      title = '¡Comienza aquí!';
      message = 'Agrega tu primera materia con el botón "Agregar Materia".';
      icon = Icons.add_circle_outline_rounded;
      iconColor = Theme.of(context).colorScheme.primary;
    } else if (linkedCount == totalSubjects && totalSubjects > 0) {
      title = '¡Planificación óptima!';
      message = 'El 100% de tus materias tienen tareas o clases vinculadas.';
      icon = Icons.verified_rounded;
      iconColor = Colors.amber;
    } else if (linkedCount > 0) {
      final unlinked = totalSubjects - linkedCount;
      title = 'Buen seguimiento';
      message =
          '$linkedCount de $totalSubjects materias activas. Tienes $unlinked sin vincular.';
      icon = Icons.trending_up_rounded;
      iconColor = Colors.green;
    } else {
      title = '¡Siguiente paso!';
      message = 'Asigna tareas o bloques de horario a tus materias.';
      icon = Icons.assignment_outlined;
      iconColor = Colors.orange;
    }

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant
              .withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
