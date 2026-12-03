import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/form_widgets.dart';
import '../note_controller.dart';
import '../note_model.dart';
import '../note_rich_text.dart';
import 'widgets/note_format_toolbar.dart';
import '../../subjects/subject_controller.dart';

class NoteFormScreen extends StatefulWidget {
  final NoteController noteController;
  final SubjectController subjectController;
  final NoteModel? noteToEdit;
  final String? initialSubjectId;
  final String? initialFolderId;

  const NoteFormScreen({
    super.key,
    required this.noteController,
    required this.subjectController,
    this.noteToEdit,
    this.initialSubjectId,
    this.initialFolderId,
  });

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final RichNoteEditingController _contentCtrl;
  final FocusNode _contentFocus = FocusNode();

  String? _selectedSubjectId;
  String? _selectedFolderId;
  bool _isPinned = false;

  bool get _isEditing => widget.noteToEdit != null;

  @override
  void initState() {
    super.initState();
    final note = widget.noteToEdit;
    _titleCtrl = TextEditingController(text: note?.title ?? '');
    _contentCtrl = RichNoteEditingController(text: note?.content ?? '');
    _selectedSubjectId = note?.subjectId ?? widget.initialSubjectId;
    _selectedFolderId = note?.folderId ?? widget.initialFolderId;
    _isPinned = note?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _contentFocus.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubjectId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Selecciona una materia.')));
      return;
    }

    HapticFeedback.lightImpact();
    final now = DateTime.now();

    if (_isEditing) {
      final updated = widget.noteToEdit!.copyWith(
        title: _titleCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        subjectId: _selectedSubjectId!,
        folderId: _selectedFolderId,
        isPinned: _isPinned,
        updatedAt: now,
      );
      Navigator.of(context).pop(updated);
    } else {
      final newNote = NoteModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        subjectId: _selectedSubjectId!,
        folderId: _selectedFolderId,
        isPinned: _isPinned,
        createdAt: now,
        updatedAt: now,
      );
      Navigator.of(context).pop(newNote);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final subjects = widget.subjectController.subjects;

    // Si la materia seleccionada cambia, resetea la carpeta si ya no pertenece
    final foldersForSubject = _selectedSubjectId != null
        ? widget.noteController.getFoldersForSubject(_selectedSubjectId!)
        : <NoteFolderModel>[];
    final folderIds = foldersForSubject.map((f) => f.id).toSet();
    if (_selectedFolderId != null && !folderIds.contains(_selectedFolderId)) {
      _selectedFolderId = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Nota' : 'Nueva Nota'),
        centerTitle: false,
        elevation: 0,
        actions: [
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Guardar'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: formPagePadding(context),
          children: [
            // ── Materia ────────────────────────────────────────────────
            Text(
              'Materia',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (subjects.isEmpty)
              Card(
                color: colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'No hay materias registradas. Agrega una primero.',
                    style: TextStyle(color: colorScheme.onErrorContainer),
                  ),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: subjects.map((s) {
                  final isSelected = s.id == _selectedSubjectId;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _selectedSubjectId = s.id;
                        _selectedFolderId = null; // resetea carpeta
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? s.color.withValues(alpha: 0.2)
                            : colorScheme.surfaceContainerHighest.withValues(
                                alpha: 0.5,
                              ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? s.color
                              : colorScheme.outlineVariant,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(s.icon, color: s.color, size: 18),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              s.name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected ? s.color : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 20),

            // ── Carpeta ────────────────────────────────────────────────
            Text(
              'Carpeta (opcional)',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_selectedSubjectId == null)
              Text(
                'Selecciona una materia para ver sus carpetas.',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              )
            else if (foldersForSubject.isEmpty)
              Text(
                'Sin carpetas en esta materia. La nota se guardará suelta.',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              )
            else
              DropdownButtonFormField<String?>(
                key: ValueKey(_selectedFolderId),
                initialValue: _selectedFolderId,
                isExpanded: true,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
                hint: const Text('Sin carpeta (nota suelta)'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Sin carpeta (nota suelta)'),
                  ),
                  ...foldersForSubject.map(
                    (f) => DropdownMenuItem<String?>(
                      value: f.id,
                      child: Text(f.name, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (val) => setState(() => _selectedFolderId = val),
              ),
            const SizedBox(height: 20),

            // ── Título ─────────────────────────────────────────────────
            TextFormField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: 'Título',
                prefixIcon: const Icon(Icons.title_rounded),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'El título no puede estar vacío.'
                  : null,
            ),
            const SizedBox(height: 16),

            // ── Contenido ──────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colorScheme.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: colorScheme.surfaceContainer,
                    child: NoteFormatToolbar(
                      controller: _contentCtrl,
                      focusNode: _contentFocus,
                    ),
                  ),
                  Divider(height: 1, color: colorScheme.outlineVariant),
                  TextField(
                    controller: _contentCtrl,
                    focusNode: _contentFocus,
                    decoration: const InputDecoration(
                      hintText: 'Escribe el contenido de tu nota…',
                      filled: false,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(14),
                    ),
                    maxLines: 14,
                    minLines: 7,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: TextInputType.multiline,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Selecciona texto y usa la barra para darle formato.',
              style: TextStyle(
                fontSize: 11.5,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),

            // ── Marcar como importante ─────────────────────────────────
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: _isPinned
                      ? colorScheme.primary.withValues(alpha: 0.5)
                      : colorScheme.outlineVariant,
                ),
              ),
              child: SwitchListTile(
                secondary: Icon(
                  _isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                  color: _isPinned ? colorScheme.primary : null,
                ),
                title: const Text('Marcar como importante'),
                subtitle: const Text(
                  'Aparecerá destacada al inicio de la lista',
                ),
                value: _isPinned,
                onChanged: (val) {
                  HapticFeedback.selectionClick();
                  setState(() => _isPinned = val);
                },
              ),
            ),
            const SizedBox(height: 20),
            FormSubmitButton(
              onPressed: _save,
              icon: Icons.save_rounded,
              label: _isEditing ? 'Guardar Cambios' : 'Crear Nota',
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
