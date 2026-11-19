import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/widgets/delete_confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/module_title_badge.dart';
import '../../subjects/subject_controller.dart';
import '../../subjects/subject_model.dart';
import '../schedules_controller.dart';
import '../schedules_model.dart';
import 'schedules_form_screen.dart';

class ScheduleScreen extends StatefulWidget {
  final SubjectController subjectController;
  final ScheduleController scheduleController;

  const ScheduleScreen({
    super.key,
    required this.subjectController,
    required this.scheduleController,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int _selectedDay = DateTime.now().weekday > 5
      ? 1
      : DateTime.now().weekday; // Lunes a Viernes por defecto

  final List<String> _days = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  void _showScheduleForm({ScheduleModel? scheduleToEdit}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => ScheduleFormSheet(
        initialDay: _selectedDay,
        subjectController: widget.subjectController,
        scheduleController: widget.scheduleController,
        scheduleToEdit: scheduleToEdit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final schedulesSection = Column(
      children: [
        // Selector horizontal de días
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: List.generate(_days.length, (index) {
              final dayNumber = index + 1;
              final isSelected = _selectedDay == dayNumber;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(_days[index]),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedDay = dayNumber);
                    }
                  },
                ),
              );
            }),
          ),
        ),
        const Divider(height: 1),

        // Lista de Bloques de Horario para el Día Seleccionado
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              widget.scheduleController,
              widget.subjectController,
            ]),
            builder: (context, _) {
              final daySchedules =
                  widget.scheduleController.getSchedulesForDay(_selectedDay);

              if (daySchedules.isEmpty) {
                return EmptyStateWidget(
                  key: ValueKey(_selectedDay),
                  icon: Icons.calendar_month_rounded,
                  title: 'Sin clases registradas',
                  subtitle:
                      'No hay bloques de clase programados para el ${_days[_selectedDay - 1]}. ¡Aprovecha el tiempo o agrega uno nuevo!',
                  buttonLabel: 'Agregar Bloque',
                  buttonIcon: Icons.add_rounded,
                  onButtonPressed: () => _showScheduleForm(),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: daySchedules.length,
                itemBuilder: (context, index) {
                  final item = daySchedules[index];
                  final subject = widget.subjectController.subjects.firstWhere(
                    (s) => s.name == item.subjectId,
                    orElse: () => SubjectModel(
                      id: '',
                      name: item.subjectId,
                      color: Colors.blue,
                    ),
                  );

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: subject.color.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: InkWell(
                      onTap: () => _showScheduleForm(scheduleToEdit: item),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: subject.color.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.access_time_rounded,
                                        size: 18,
                                        color: subject.color,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.formatTimeRange(context),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                          color: subject.color,
                                        ),
                                      ),
                                      Text(
                                        item.formattedDuration,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: subject.color
                                              .withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        subject.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.person_outline,
                                            size: 15,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              'Prof: ${item.teacher}',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                color: Colors.grey,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.meeting_room_outlined,
                                            size: 15,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              'Aula: ${item.classroom}',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                color: Colors.grey,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Editar bloque',
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(6),
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        size: 20,
                                        color: colorScheme.primary,
                                      ),
                                      onPressed: () => _showScheduleForm(
                                        scheduleToEdit: item,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Eliminar bloque',
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(6),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 20,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () {
                                        showDeleteConfirmationDialog(
                                          context: context,
                                          title: 'Eliminar bloque de horario',
                                          message:
                                              '¿Estás seguro de que deseas eliminar este bloque de clase (${subject.name})? Esta acción no se puede deshacer.',
                                          onConfirm: () => widget
                                              .scheduleController
                                              .deleteSchedule(item.id),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Barra compacta de control de asistencias y faltas
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colorScheme.outlineVariant
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.how_to_reg_rounded,
                                          size: 15,
                                          color: colorScheme.primary,
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            'Asistidas: ${item.attendedCount} • Faltas: ${item.missedCount}',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Botón + Asistí
                                  InkWell(
                                    borderRadius: BorderRadius.circular(6),
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      widget.scheduleController
                                          .incrementAttendance(item.id);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.green
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: Colors.green
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.check_rounded,
                                            size: 13,
                                            color: Colors.green,
                                          ),
                                          SizedBox(width: 3),
                                          Text(
                                            '+ Asistí',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  // Botón + Falté
                                  InkWell(
                                    borderRadius: BorderRadius.circular(6),
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      widget.scheduleController
                                          .incrementAbsence(item.id);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: Colors.redAccent
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.close_rounded,
                                            size: 13,
                                            color: Colors.redAccent,
                                          ),
                                          SizedBox(width: 3),
                                          Text(
                                            '+ Falté',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.redAccent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );

    final attendanceSection = Container(
      color: colorScheme.primaryContainer.withValues(alpha: 0.1),
      child: ListenableBuilder(
        listenable: widget.scheduleController,
        builder: (context, _) {
          final totalAttended = widget.scheduleController.totalAttendedCount;
          final totalMissed = widget.scheduleController.totalMissedCount;
          final totalSessions = widget.scheduleController.totalSessionsCount;
          final attendancePct =
              widget.scheduleController.overallAttendancePercentage;

          return ListView(
            padding: const EdgeInsets.all(12.0),
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.fact_check_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Control de Asistencia',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AttendancePieChartCard(
                attendancePercentage: attendancePct,
                attendedCount: totalAttended,
                missedCount: totalMissed,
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
              AttendanceBarChartCard(
                attendedCount: totalAttended,
                missedCount: totalMissed,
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
              AttendanceStatusCard(
                attendancePercentage: attendancePct,
                totalSessions: totalSessions,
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
          );
        },
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const ModuleTitleBadge(
          icon: Icons.calendar_month_rounded,
          title: 'Horarios de Clase',
        ),
        centerTitle: false,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScheduleForm(),
        icon: const Icon(Icons.add_alarm),
        label: const Text('Agregar Bloque'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 720;

          if (isMobile) {
            return Column(
              children: [
                Expanded(child: schedulesSection),
                ExpansionTile(
                  title: const Text(
                    '📊 Ver Control de Asistencia',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  children: [
                    SizedBox(
                      height: 320,
                      child: attendanceSection,
                    ),
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: schedulesSection),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
              Expanded(flex: 1, child: attendanceSection),
            ],
          );
        },
      ),
    );
  }
}

class AttendancePieChartCard extends StatelessWidget {
  final double attendancePercentage;
  final int attendedCount;
  final int missedCount;

  const AttendancePieChartCard({
    super.key,
    required this.attendancePercentage,
    required this.attendedCount,
    required this.missedCount,
  });

  @override
  Widget build(BuildContext context) {
    final total = attendedCount + missedCount;
    final targetValue = total == 0 ? 0.0 : attendancePercentage;
    final colorScheme = Theme.of(context).colorScheme;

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
                'Porcentaje de Asistencia',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
              ),
            ),
            const SizedBox(height: 14),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: targetValue),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                final double scaleFactor =
                    total == 0 ? 0.9 : 0.9 + (value / 1000);

                return AnimatedScale(
                  scale: scaleFactor,
                  duration: const Duration(milliseconds: 300),
                  child: SizedBox(
                    height: 100,
                    width: 100,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 90,
                          width: 90,
                          child: CircularProgressIndicator(
                            value: total == 0 ? 0 : value / 100,
                            strokeWidth: 12,
                            backgroundColor: total == 0
                                ? colorScheme.surfaceContainerHighest
                                : Colors.redAccent.shade100,
                            color: Colors.green,
                          ),
                        ),
                        Text(
                          '${value.toInt()}%',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegend(Colors.green, 'Asistidas ($attendedCount)'),
                _buildLegend(Colors.redAccent, 'Faltas ($missedCount)'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class AttendanceBarChartCard extends StatelessWidget {
  final int attendedCount;
  final int missedCount;

  const AttendanceBarChartCard({
    super.key,
    required this.attendedCount,
    required this.missedCount,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = attendedCount > missedCount ? attendedCount : missedCount;
    final effectiveMax = maxVal == 0 ? 4 : maxVal + 1;
    final colorScheme = Theme.of(context).colorScheme;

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
                'Relación de Asistencia',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar(
                  context,
                  label: 'Asistidas',
                  count: attendedCount,
                  maxVal: effectiveMax,
                  color: Colors.green,
                ),
                _buildBar(
                  context,
                  label: 'Faltas',
                  count: missedCount,
                  maxVal: effectiveMax,
                  color: Colors.redAccent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(
    BuildContext context, {
    required String label,
    required int count,
    required int maxVal,
    required Color color,
  }) {
    final double heightFactor = count / maxVal;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$count',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          height: (80 * heightFactor).clamp(6.0, 80.0),
          width: 32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class AttendanceStatusCard extends StatelessWidget {
  final double attendancePercentage;
  final int totalSessions;

  const AttendanceStatusCard({
    super.key,
    required this.attendancePercentage,
    required this.totalSessions,
  });

  @override
  Widget build(BuildContext context) {
    String title = '¡A empezar!';
    String message =
        'Registra asistencias o faltas para calcular tu porcentaje de cumplimiento.';
    IconData icon = Icons.playlist_add_check_rounded;
    Color iconColor = Theme.of(context).colorScheme.primary;

    if (totalSessions == 0) {
      title = '¡Empieza a registrar!';
      message =
          'Marca tu asistencia o falta en tus bloques de clase para monitorear tu porcentaje.';
      icon = Icons.playlist_add_check_rounded;
      iconColor = Theme.of(context).colorScheme.primary;
    } else if (attendancePercentage >= 80.0) {
      title = '¡Excelente asistencia!';
      message =
          'Mantienes un ${attendancePercentage.toInt()}% de asistencia. ¡Cumples con el mínimo requerido!';
      icon = Icons.verified_rounded;
      iconColor = Colors.green;
    } else {
      title = '⚠️ Alerta de Asistencia';
      message =
          'Tu asistencia está en ${attendancePercentage.toInt()}% (por debajo del 80%). ¡Evita acumular más faltas!';
      icon = Icons.warning_amber_rounded;
      iconColor = Colors.orange;
    }

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context)
              .colorScheme
              .outlineVariant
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                        color: Theme.of(context)
                            .colorScheme
                            .onPrimaryContainer,
                      ),
                    ),
                  ),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 11,
                      color:
                          Theme.of(context).colorScheme.onSurfaceVariant,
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