import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../subjects/subject_controller.dart';
import '../../subjects/subject_model.dart';
import '../schedules_controller.dart';
import '../schedules_model.dart';

class ScheduleFormSheet extends StatefulWidget {
  final int initialDay;
  final SubjectController subjectController;
  final ScheduleController scheduleController;
  final ScheduleModel? scheduleToEdit;

  const ScheduleFormSheet({
    super.key,
    required this.initialDay,
    required this.subjectController,
    required this.scheduleController,
    this.scheduleToEdit,
  });

  @override
  State<ScheduleFormSheet> createState() => _ScheduleFormSheetState();
}

class _ScheduleFormSheetState extends State<ScheduleFormSheet> {
  String? _selectedSubjectName;
  late Set<int> _selectedDays;
  late int _editDayOfWeek;
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 9, minute: 0);
  final _classroomController = TextEditingController();
  final _teacherController = TextEditingController();
  int _attendedCount = 0;
  int _missedCount = 0;

  final List<String> _fullDays = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  final List<String> _shortDays = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  bool get _isEditing => widget.scheduleToEdit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.scheduleToEdit;
    if (existing != null) {
      _selectedSubjectName = existing.subjectId;
      _editDayOfWeek = existing.dayOfWeek;
      _selectedDays = {existing.dayOfWeek};
      _startTime = existing.startTime;
      _endTime = existing.endTime;
      _classroomController.text =
          existing.classroom == 'Sin Aula' ? '' : existing.classroom;
      _teacherController.text =
          existing.teacher == 'Sin Profesor' ? '' : existing.teacher;
      _attendedCount = existing.attendedCount;
      _missedCount = existing.missedCount;
    } else {
      _editDayOfWeek = widget.initialDay;
      _selectedDays = {widget.initialDay};
    }
  }

  @override
  void dispose() {
    _classroomController.dispose();
    _teacherController.dispose();
    super.dispose();
  }

  bool get _isMonToFriSelected =>
      _selectedDays.length == 5 &&
      _selectedDays.containsAll([1, 2, 3, 4, 5]);

  void _toggleMonToFri() {
    setState(() {
      if (_isMonToFriSelected) {
        _selectedDays = {widget.initialDay};
      } else {
        _selectedDays = {1, 2, 3, 4, 5};
      }
    });
  }

  void _showQuickAddSubjectDialog(Function(String) onSubjectCreated) {
    final nameController = TextEditingController();
    final teacherController = TextEditingController();
    Color selectedColor = Colors.purple;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nueva Materia Rápida'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la materia',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: teacherController,
                    decoration: const InputDecoration(
                      labelText: 'Docente predeterminado (opcional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Color: '),
                      const SizedBox(width: 8),
                      ...[
                        Colors.purple,
                        Colors.blue,
                        Colors.green,
                        Colors.orange,
                        Colors.redAccent,
                      ].map((c) {
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedColor = c),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: c,
                              child: selectedColor == c
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      final newSubject = SubjectModel(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: name,
                        teacher: teacherController.text.trim(),
                        color: selectedColor,
                      );
                      widget.subjectController.addSubject(newSubject);
                      onSubjectCreated(name);
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _saveSchedules() {
    if (_selectedSubjectName == null || _selectedSubjectName!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una materia')),
      );
      return;
    }

    if (!_isEditing && _selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos un día')),
      );
      return;
    }

    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La hora de fin debe ser posterior a la de inicio'),
        ),
      );
      return;
    }

    final classroom = _classroomController.text.trim().isEmpty
        ? 'Sin Aula'
        : _classroomController.text.trim();
    final teacher = _teacherController.text.trim().isEmpty
        ? 'Sin Profesor'
        : _teacherController.text.trim();

    if (_isEditing) {
      final updated = ScheduleModel(
        id: widget.scheduleToEdit!.id,
        subjectId: _selectedSubjectName!,
        dayOfWeek: _editDayOfWeek,
        startTime: _startTime,
        endTime: _endTime,
        classroom: classroom,
        teacher: teacher,
        attendedCount: _attendedCount,
        missedCount: _missedCount,
      );
      widget.scheduleController.updateSchedule(updated);
      Navigator.pop(context);
      return;
    }

    final baseId = DateTime.now().millisecondsSinceEpoch;
    final sortedDays = _selectedDays.toList()..sort();

    final schedulesToCreate = sortedDays.map((day) {
      return ScheduleModel(
        id: '${baseId}_$day',
        subjectId: _selectedSubjectName!,
        dayOfWeek: day,
        startTime: _startTime,
        endTime: _endTime,
        classroom: classroom,
        teacher: teacher,
        attendedCount: 0,
        missedCount: 0,
      );
    }).toList();

    widget.scheduleController.addSchedules(schedulesToCreate);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 20,
        left: 16,
        right: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? 'Editar Clase / Horario' : 'Agregar Clase / Horario',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            // Selector de Materia con Botón de Creación Rápida
            ListenableBuilder(
              listenable: widget.subjectController,
              builder: (context, _) {
                final subjects = widget.subjectController.subjects;
                return Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: subjects.any((s) => s.name == _selectedSubjectName)
                            ? _selectedSubjectName
                            : null,
                        decoration: const InputDecoration(
                          labelText: 'Materia',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.book_outlined),
                        ),
                        hint: Text(
                          subjects.isEmpty
                              ? 'Sin materias'
                              : 'Seleccionar materia',
                        ),
                        items: subjects.map((subject) {
                          return DropdownMenuItem<String>(
                            value: subject.name,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 6,
                                  backgroundColor: subject.color,
                                ),
                                const SizedBox(width: 8),
                                Text(subject.name),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedSubjectName = val;
                            final sub = subjects.firstWhere(
                              (s) => s.name == val,
                              orElse: () => SubjectModel(
                                id: '',
                                name: '',
                                color: Colors.blue,
                              ),
                            );
                            if (sub.teacher.isNotEmpty) {
                              _teacherController.text = sub.teacher;
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Nueva Materia Rápida',
                      icon: const Icon(Icons.add),
                      style: IconButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                      onPressed: () => _showQuickAddSubjectDialog(
                        (newSubjectName) {
                          setState(() {
                            _selectedSubjectName = newSubjectName;
                          });
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // Selector de Día (Dropdown único al editar, selección múltiple al crear)
            if (_isEditing)
              DropdownButtonFormField<int>(
                initialValue: _editDayOfWeek,
                decoration: const InputDecoration(
                  labelText: 'Día de la semana',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                items: List.generate(_fullDays.length, (index) {
                  return DropdownMenuItem(
                    value: index + 1,
                    child: Text(_fullDays[index]),
                  );
                }),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _editDayOfWeek = val);
                  }
                },
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Repetir los días:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  ActionChip(
                    avatar: Icon(
                      _isMonToFriSelected
                          ? Icons.check_circle
                          : Icons.date_range_outlined,
                      size: 16,
                    ),
                    label: const Text('Lun - Vie'),
                    onPressed: _toggleMonToFri,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: List.generate(_shortDays.length, (index) {
                  final dayNumber = index + 1;
                  final isSelected = _selectedDays.contains(dayNumber);
                  return FilterChip(
                    label: Text(_shortDays[index]),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedDays.add(dayNumber);
                        } else {
                          _selectedDays.remove(dayNumber);
                        }
                      });
                    },
                  );
                }),
              ),
            ],
            const SizedBox(height: 12),

            // Selector Delimitador de Horas (Inicio y Fin)
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    leading: const Icon(Icons.access_time),
                    title: const Text('Inicio', style: TextStyle(fontSize: 12)),
                    subtitle: Text(
                      _startTime.format(context),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _startTime,
                      );
                      if (picked != null) {
                        setState(() => _startTime = picked);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    leading: const Icon(Icons.access_time_filled),
                    title: const Text('Fin', style: TextStyle(fontSize: 12)),
                    subtitle: Text(
                      _endTime.format(context),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _endTime,
                      );
                      if (picked != null) {
                        setState(() => _endTime = picked);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Aula y Profesor
            TextField(
              controller: _classroomController,
              decoration: const InputDecoration(
                labelText: 'Aula / Salón (ej. Edificio B-201)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.meeting_room_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _teacherController,
              decoration: const InputDecoration(
                labelText: 'Docente / Profesor',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            if (_isEditing) ...[
              const Divider(height: 28),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.fact_check_outlined,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Control de Asistencia',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            setState(() {
                              _attendedCount = 0;
                              _missedCount = 0;
                            });
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 14),
                          label: const Text(
                            'Reiniciar',
                            style: TextStyle(fontSize: 11),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.green.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Asistidas:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                        size: 18,
                                        color: Colors.green,
                                      ),
                                      onPressed: _attendedCount > 0
                                          ? () => setState(
                                              () => _attendedCount--)
                                          : null,
                                    ),
                                    Text(
                                      '$_attendedCount',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                        size: 18,
                                        color: Colors.green,
                                      ),
                                      onPressed: () => setState(
                                          () => _attendedCount++),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.redAccent.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Faltas:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.redAccent,
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                        size: 18,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: _missedCount > 0
                                          ? () => setState(
                                              () => _missedCount--)
                                          : null,
                                    ),
                                    Text(
                                      '$_missedCount',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                        size: 18,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () =>
                                          setState(() => _missedCount++),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: Icon(_isEditing ? Icons.check : Icons.save),
              label: Text(
                _isEditing
                    ? 'Actualizar Horario'
                    : (_selectedDays.length > 1
                        ? 'Guardar en ${_selectedDays.length} días'
                        : 'Guardar Horario'),
              ),
              onPressed: _saveSchedules,
            ),
          ],
        ),
      ),
    );
  }
}