import 'package:flutter/material.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../subjects/subject_controller.dart';
import '../../subjects/subject_model.dart';
import '../tasks_model.dart';

class TasksFormScreen extends StatefulWidget {
  final TasksModel? taskToEdit;
  final SubjectController subjectController;

  const TasksFormScreen({
    super.key,
    this.taskToEdit,
    required this.subjectController,
  });

  @override
  State<TasksFormScreen> createState() => _TasksFormScreenState();
}

class _TasksFormScreenState extends State<TasksFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  String? _selectedSubjectName;
  late DateTime _selectedDueDate;
  late RepeatOption _selectedRepeatOption;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.taskToEdit?.title ?? '');
    _descriptionController = TextEditingController(text: widget.taskToEdit?.description ?? '');
    _selectedSubjectName = widget.taskToEdit?.subjectId;
    _selectedDueDate = widget.taskToEdit?.dueDate ?? DateTime.now();
    _selectedRepeatOption = widget.taskToEdit?.repeatOption ?? RepeatOption.none;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  void _showQuickAddSubjectDialog() {
    final nameController = TextEditingController();
    final teacherController = TextEditingController();
    Color selectedColor = Colors.blue;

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
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: teacherController,
                    decoration: const InputDecoration(
                      labelText: 'Docente (opcional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Color: '),
                      const SizedBox(width: 8),
                      ...[Colors.blue, Colors.indigo, Colors.green, Colors.orange, Colors.redAccent].map((c) {
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedColor = c),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: c,
                              child: selectedColor == c ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                            ),
                          ),
                        );
                      }),
                    ],
                  )
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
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
                      setState(() {
                        _selectedSubjectName = name;
                      });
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

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      if (_selectedSubjectName == null || _selectedSubjectName!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor selecciona una materia')),
        );
        return;
      }

      final task = TasksModel(
        id: widget.taskToEdit?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dueDate: _selectedDueDate,
        isCompleted: widget.taskToEdit?.isCompleted ?? false,
        subjectId: _selectedSubjectName!,
        repeatOption: _selectedRepeatOption,
      );

      Navigator.of(context).pop(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.taskToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Tarea' : 'Nueva Tarea'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: formPagePadding(context),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título de la tarea',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (val) => (val == null || val.trim().isEmpty) ? 'Ingresa un título' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                prefixIcon: Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 16),

            ListenableBuilder(
              listenable: widget.subjectController,
              builder: (context, _) {
                final subjects = widget.subjectController.subjects;
                final currentVal = subjects.any((s) => s.name == _selectedSubjectName)
                    ? _selectedSubjectName
                    : null;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: currentVal,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Materia',
                          prefixIcon: Icon(Icons.book),
                        ),
                        hint: Text(subjects.isEmpty
                            ? 'Sin materias registradas'
                            : 'Selecciona una materia'),
                        items: subjects.map((subject) {
                          return DropdownMenuItem<String>(
                            value: subject.name,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 7,
                                  backgroundColor: subject.color,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    subject.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() => _selectedSubjectName = val);
                        },
                        validator: (val) =>
                            (val == null || val.isEmpty) ? 'Selecciona una materia' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FieldAddButton(
                      onPressed: _showQuickAddSubjectDialog,
                      tooltip: 'Agregar nueva materia',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<RepeatOption>(
              initialValue: _selectedRepeatOption,
              decoration: const InputDecoration(
                labelText: 'Repetir tarea',
                prefixIcon: Icon(Icons.repeat),
              ),
              items: const [
                DropdownMenuItem(value: RepeatOption.none, child: Text('Sin repetición')),
                DropdownMenuItem(value: RepeatOption.daily, child: Text('Diariamente')),
                DropdownMenuItem(value: RepeatOption.weekly, child: Text('Semanalmente')),
                DropdownMenuItem(value: RepeatOption.monthly, child: Text('Mensualmente')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedRepeatOption = val);
                }
              },
            ),
            const SizedBox(height: 16),

            PickerField(
              label: 'Fecha de entrega',
              value:
                  '${_selectedDueDate.day}/${_selectedDueDate.month}/${_selectedDueDate.year}',
              icon: Icons.calendar_today,
              onTap: _pickDueDate,
            ),
            const SizedBox(height: 24),

            FormSubmitButton(
              onPressed: _saveTask,
              icon: Icons.save_rounded,
              label: isEditing ? 'Guardar Cambios' : 'Crear Tarea',
            ),
          ],
        ),
      ),
    );
  }
}