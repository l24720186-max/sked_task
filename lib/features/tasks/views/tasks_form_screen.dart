import 'package:flutter/material.dart';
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
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: teacherController,
                    decoration: const InputDecoration(
                      labelText: 'Docente (opcional)',
                      border: OutlineInputBorder(),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título de la tarea',
                  border: OutlineInputBorder(),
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
                  border: OutlineInputBorder(),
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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: currentVal,
                          decoration: const InputDecoration(
                            labelText: 'Materia',
                            border: OutlineInputBorder(),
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
                                  Text(subject.name),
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
                      IconButton.filledTonal(
                        onPressed: _showQuickAddSubjectDialog,
                        icon: const Icon(Icons.add),
                        tooltip: 'Agregar nueva materia',
                        style: IconButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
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
                  border: OutlineInputBorder(),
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

              ListTile(
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(4),
                ),
                leading: const Icon(Icons.calendar_today),
                title: const Text('Fecha de entrega'),
                subtitle: Text(
                  '${_selectedDueDate.day}/${_selectedDueDate.month}/${_selectedDueDate.year}',
                ),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: _pickDueDate,
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _saveTask,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.save),
                label: Text(
                  isEditing ? 'Guardar Cambios' : 'Crear Tarea',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}