import 'package:flutter/material.dart';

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

  // Altura base por cada hora de clase (2h = 184px, 1h = 92px)
  static const double _baseHourHeight = 92.0;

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
    return Scaffold(
      appBar: AppBar(title: const Text('Horarios de Clase')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showScheduleForm(),
        icon: const Icon(Icons.add_alarm),
        label: const Text('Agregar Bloque'),
      ),
      body: Column(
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
                final daySchedules = widget.scheduleController
                    .getSchedulesForDay(_selectedDay);

                if (daySchedules.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No hay clases registradas para el ${_days[_selectedDay - 1]}',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daySchedules.length,
                  itemBuilder: (context, index) {
                    final item = daySchedules[index];
                    final subject = widget.subjectController.subjects
                        .firstWhere(
                          (s) => s.name == item.subjectId,
                          orElse: () => SubjectModel(
                            id: '',
                            name: item.subjectId,
                            color: Colors.blue,
                          ),
                        );

                    final double blockHeight =
                        (item.durationInHours * _baseHourHeight).clamp(88.0, 500.0);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: subject.color.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => _showScheduleForm(scheduleToEdit: item),
                        child: SizedBox(
                          height: blockHeight,
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: subject.color.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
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
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Editar bloque',
                                        constraints: const BoxConstraints(),
                                        padding: const EdgeInsets.all(6),
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          size: 20,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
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
                                        onPressed: () => widget
                                            .scheduleController
                                            .deleteSchedule(item.id),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }
}