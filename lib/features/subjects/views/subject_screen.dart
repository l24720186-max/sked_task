import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../tasks/tasks_controller.dart';
import '../../tasks/tasks_model.dart';
import '../subject_controller.dart';
import '../subject_model.dart';

class SubjectScreen extends StatefulWidget {
  final SubjectController controller;
  final TaskController? taskController; // <-- Agregado para vincular tareas

  const SubjectScreen({
    super.key,
    required this.controller,
    this.taskController,
  });

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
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

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Materias')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final subjects = widget.controller.subjects;

          if (subjects.isEmpty) {
            return _EmptySubjectsWidget(
              onAddSubject: () => _showSubjectDialog(),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    color: colorScheme.outlineVariant.withValues(alpha: 0.3),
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
                    backgroundColor: subject.color.withValues(alpha: 0.18),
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
                          HapticFeedback.mediumImpact();
                          widget.controller.deleteSubject(subject.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          _showSubjectDialog();
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  /// Diálogo para crear una tarea ligada directamente a la materia actual
  void _showAddTaskForSubjectDialog(SubjectModel subject) {
    if (widget.taskController == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El controlador de tareas no está configurado.')),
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
                          lastDate: DateTime.now().add(const Duration(days: 365)),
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

class _EmptySubjectsWidget extends StatelessWidget {
  final VoidCallback onAddSubject;

  const _EmptySubjectsWidget({required this.onAddSubject});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 64,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Sin materias registradas',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Agrega tus asignaturas para organizarte mejor y relacionarlas con tus tareas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onAddSubject,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Agregar Materia'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}