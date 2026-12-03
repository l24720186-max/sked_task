import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/widgets/add_action_button.dart';
import '../../../core/widgets/delete_confirmation_dialog.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/module_title_badge.dart';
import '../../../core/widgets/panel_header.dart';
import '../../../core/widgets/slidable_action_card.dart';
import '../../subjects/subject_controller.dart';
import '../note_controller.dart';
import '../note_model.dart';
import '../note_rich_text.dart';
import 'note_form_screen.dart';

class NotesScreen extends StatefulWidget {
  final NoteController noteController;
  final SubjectController subjectController;

  const NotesScreen({
    super.key,
    required this.noteController,
    required this.subjectController,
  });

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  /// En pantallas angostas: false = vista de apuntes, true = resumen.
  bool _showSummary = false;
  String? _selectedSubjectId;
  String? _selectedFolderId;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  bool get _canCreateFolder =>
      _selectedSubjectId != null && _selectedFolderId == null;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openFolder(NoteFolderModel folder) {
    setState(() => _selectedFolderId = folder.id);
  }

  void _backFromFolder() {
    setState(() => _selectedFolderId = null);
  }

  Future<void> _openNoteForm({NoteModel? noteToEdit}) async {
    HapticFeedback.lightImpact();
    final result = await Navigator.of(context).push<NoteModel>(
      MaterialPageRoute(
        builder: (_) => NoteFormScreen(
          noteController: widget.noteController,
          subjectController: widget.subjectController,
          noteToEdit: noteToEdit,
          initialSubjectId: _selectedSubjectId,
          initialFolderId: _selectedFolderId,
        ),
      ),
    );
    if (result != null) {
      if (noteToEdit != null) {
        widget.noteController.updateNote(result);
      } else {
        widget.noteController.addNote(result);
      }
    }
  }

  Future<void> _showNewFolderDialog() async {
    if (_selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una materia para crear una carpeta.'),
        ),
      );
      return;
    }
    final ctrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva Carpeta'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Nombre de la carpeta',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) Navigator.pop(ctx, true);
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    final name = ctrl.text.trim();
    ctrl.dispose();
    if (confirmed == true && name.isNotEmpty) {
      HapticFeedback.lightImpact();
      widget.noteController.addFolder(
        NoteFolderModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          subjectId: _selectedSubjectId!,
          createdAt: DateTime.now(),
        ),
      );
    }
  }

  Future<void> _renameFolder(NoteFolderModel folder) async {
    final ctrl = TextEditingController(text: folder.name);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Renombrar Carpeta'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) Navigator.pop(ctx, true);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    final name = ctrl.text.trim();
    ctrl.dispose();
    if (confirmed == true && name.isNotEmpty) {
      widget.noteController.renameFolder(folder.id, name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = MediaQuery.sizeOf(context).width < 720;
    final showFab = isMobile && !_showSummary;
    final double listBottomPadding = isMobile
        ? AddActionFab.listBottomPadding(count: _canCreateFolder ? 2 : 1)
        : 24;

    return Scaffold(
      appBar: AppBar(
        title: const ModuleTitleBadge(
          icon: Icons.sticky_note_2_rounded,
          title: 'Notas Rápidas',
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          if (!isMobile) ...[
            if (_canCreateFolder)
              AddActionBarButton(
                onPressed: _showNewFolderDialog,
                icon: Icons.create_new_folder_rounded,
                label: 'Nueva Carpeta',
                secondary: true,
              ),
            AddActionBarButton(
              onPressed: () => _openNoteForm(),
              icon: Icons.edit_note_rounded,
              label: 'Nueva Nota',
            ),
          ],
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.noteController,
          widget.subjectController,
        ]),
        builder: (context, _) {
          final leftSection = _buildLeftSection(
            context,
            listBottomPadding: listBottomPadding,
          );
          final rightSection = _buildRightPanel(context);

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
                          icon: Icon(Icons.sticky_note_2_outlined),
                          label: Text('Apuntes'),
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
                      child: _showSummary ? rightSection : leftSection,
                    ),
                  ),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: leftSection),
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
              Expanded(flex: 1, child: rightSection),
            ],
          );
        },
      ),
      floatingActionButton: showFab
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_canCreateFolder) ...[
                  AddActionFab(
                    heroTag: 'fab_folder',
                    onPressed: _showNewFolderDialog,
                    icon: Icons.create_new_folder_rounded,
                    label: 'Nueva Carpeta',
                    secondary: true,
                  ),
                  const SizedBox(height: AddActionFab.gap),
                ],
                AddActionFab(
                  heroTag: 'fab_note',
                  onPressed: () => _openNoteForm(),
                  icon: Icons.edit_note_rounded,
                  label: 'Nueva Nota',
                ),
              ],
            )
          : null,
    );
  }

  // ─── Sección izquierda ───────────────────────────────────────────────────
  Widget _buildLeftSection(
    BuildContext context, {
    required double listBottomPadding,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final subjects = widget.subjectController.subjects;

    return Column(
      children: [
        // Selector de materias
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              _subjectChip(
                context,
                label: 'Todas',
                icon: Icons.sticky_note_2_outlined,
                color: colorScheme.primary,
                isSelected: _selectedSubjectId == null,
                onTap: () => setState(() {
                  _selectedSubjectId = null;
                  _selectedFolderId = null;
                }),
              ),
              const SizedBox(width: 6),
              ...subjects.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _subjectChip(
                    context,
                    label: s.name,
                    icon: s.icon,
                    color: s.color,
                    isSelected: _selectedSubjectId == s.id,
                    onTap: () => setState(() {
                      _selectedSubjectId = s.id;
                      _selectedFolderId = null;
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Barra de búsqueda
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Buscar notas…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 10),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        const SizedBox(height: 10),

        Expanded(
          child: _searchQuery.isNotEmpty
              ? _buildSearchResults(context, listBottomPadding: listBottomPadding)
              : _buildBrowseView(context, listBottomPadding: listBottomPadding),
        ),
      ],
    );
  }

  Widget _subjectChip(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final outline = Theme.of(context).colorScheme.outline;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : outline,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: isSelected ? color : null,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Vista de navegación ─────────────────────────────────────────────────
  Widget _buildBrowseView(
    BuildContext context, {
    required double listBottomPadding,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final noteCtrl = widget.noteController;
    final subjects = widget.subjectController.subjects;

    if (subjects.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.sticky_note_2_rounded,
        title: 'Sin materias aún',
        subtitle:
            'Registra tus materias primero para organizar tus notas por asignatura.',
      );
    }

    // Dentro de una carpeta
    if (_selectedFolderId != null) {
      final folderMatch = noteCtrl.folders
          .where((f) => f.id == _selectedFolderId)
          .toList();
      if (folderMatch.isEmpty) {
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _backFromFolder());
        return const SizedBox.shrink();
      }
      final folder = folderMatch.first;
      final notesInFolder =
          noteCtrl.getNotesForFolder(_selectedFolderId!);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Volver',
                  onPressed: _backFromFolder,
                ),
                Icon(Icons.folder_rounded,
                    color: colorScheme.primary, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    folder.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: notesInFolder.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.note_add_rounded,
                    title: 'Carpeta vacía',
                    subtitle:
                        'No hay notas en "${folder.name}". ¡Crea la primera!',
                    buttonLabel: 'Nueva Nota',
                    buttonIcon: Icons.edit_note_rounded,
                  onButtonPressed: () => _openNoteForm(),
                )
              : _buildNotesList(
                  context,
                  notesInFolder,
                  bottomPadding: listBottomPadding,
                ),
          ),
        ],
      );
    }

    // Vista raíz
    final subId = _selectedSubjectId;
    final folders = subId != null
        ? noteCtrl.getFoldersForSubject(subId)
        : noteCtrl.folders.toList();
    final notes = subId != null
        ? noteCtrl.getLooseNotesForSubject(subId)
        : noteCtrl.notes.where((n) => n.folderId == null).toList();

    if (folders.isEmpty && notes.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.sticky_note_2_rounded,
        title: subId != null ? 'Sin apuntes aún' : 'Sin notas registradas',
        subtitle: subId != null
            ? 'No hay notas ni carpetas en esta materia. ¡Empieza a tomar apuntes!'
            : 'Selecciona una materia o crea tu primera nota.',
        buttonLabel: 'Nueva Nota',
        buttonIcon: Icons.edit_note_rounded,
        onButtonPressed: () => _openNoteForm(),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(12, 8, 12, listBottomPadding),
      children: [
        if (folders.isNotEmpty) ...[
          _sectionHeader(
              context, 'Carpetas', Icons.folder_rounded),
          ...folders.map((f) => _buildFolderTile(context, f)),
          const SizedBox(height: 16),
        ],
        if (notes.isNotEmpty) ...[
          _sectionHeader(context, 'Notas sueltas',
              Icons.sticky_note_2_outlined),
          _buildNotesList(context, notes, embedded: true),
        ],
      ],
    );
  }

  Widget _sectionHeader(
      BuildContext context, String label, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFolderTile(BuildContext context, NoteFolderModel folder) {
    final colorScheme = Theme.of(context).colorScheme;
    final count =
        widget.noteController.getNotesForFolder(folder.id).length;

    final subjectMatch = widget.subjectController.subjects
        .where((s) => s.id == folder.subjectId)
        .toList();
    final subjectColor = subjectMatch.isNotEmpty
        ? subjectMatch.first.color
        : colorScheme.primary;

    void confirmDelete() {
      showDeleteConfirmationDialog(
        context: context,
        title: 'Eliminar carpeta',
        message:
            '¿Eliminar "${folder.name}"? Sus notas quedarán sueltas en la materia.',
        onConfirm: () => widget.noteController.deleteFolder(folder.id),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SlidableActionCard(
        slidableKey: ValueKey('folder_${folder.id}'),
        editLabel: 'Renombrar',
        borderRadius: 12,
        onEdit: () => _renameFolder(folder),
        onDelete: confirmDelete,
        child: Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: subjectColor.withValues(alpha: 0.3)),
          ),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: subjectColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.folder_rounded,
                  color: subjectColor, size: 24),
            ),
            title: Text(folder.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              '$count ${count == 1 ? 'nota' : 'notas'}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'rename') _renameFolder(folder);
                if (value == 'delete') confirmDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Renombrar')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Eliminar carpeta',
                      style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
            onTap: () => _openFolder(folder),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildNotesList(
    BuildContext context,
    List<NoteModel> rawNotes, {
    bool embedded = false,
    double bottomPadding = 100,
  }) {
    final sorted = [...rawNotes]..sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });

    final children =
        sorted.map((n) => _buildNoteCard(context, n)).toList();

    if (embedded) return Column(children: children);
    return ListView(
      padding: EdgeInsets.fromLTRB(12, 8, 12, bottomPadding),
      children: children,
    );
  }

  Widget _buildNoteCard(BuildContext context, NoteModel note) {
    final colorScheme = Theme.of(context).colorScheme;

    final subjectMatch = widget.subjectController.subjects
        .where((s) => s.id == note.subjectId)
        .toList();
    final subjectColor = subjectMatch.isNotEmpty
        ? subjectMatch.first.color
        : colorScheme.primary;
    final subjectName = subjectMatch.isNotEmpty
        ? subjectMatch.first.name
        : note.subjectId;

    String? folderName;
    if (note.folderId != null) {
      final folderMatch = widget.noteController.folders
          .where((f) => f.id == note.folderId)
          .toList();
      if (folderMatch.isNotEmpty) folderName = folderMatch.first.name;
    }

    void confirmDelete() {
      showDeleteConfirmationDialog(
        context: context,
        title: 'Eliminar nota',
        message:
            '¿Eliminar "${note.title}"? Esta acción no se puede deshacer.',
        onConfirm: () => widget.noteController.deleteNote(note.id),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SlidableActionCard(
        slidableKey: ValueKey('note_${note.id}'),
        borderRadius: 14,
        onEdit: () => _openNoteForm(noteToEdit: note),
        onDelete: confirmDelete,
        child: Card(
          elevation: note.isPinned ? 1 : 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: note.isPinned
                  ? colorScheme.primary.withValues(alpha: 0.5)
                  : subjectColor.withValues(alpha: 0.25),
              width: note.isPinned ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _openNoteForm(noteToEdit: note),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (note.isPinned) ...[
                        Icon(Icons.push_pin_rounded,
                            size: 15, color: colorScheme.primary),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          note.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4),
                            tooltip: note.isPinned
                                ? 'Quitar de importantes'
                                : 'Marcar como importante',
                            icon: Icon(
                              note.isPinned
                                  ? Icons.push_pin_rounded
                                  : Icons.push_pin_outlined,
                              size: 18,
                              color: note.isPinned
                                  ? colorScheme.primary
                                  : null,
                            ),
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              widget.noteController.togglePin(note.id);
                            },
                          ),
                          IconButton(
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4),
                            tooltip: 'Eliminar nota',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            onPressed: confirmDelete,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      _badge(context,
                          icon: Icons.book_rounded,
                          label: subjectName,
                          color: subjectColor),
                      if (folderName != null)
                        _badge(context,
                            icon: Icons.folder_rounded,
                            label: folderName,
                            color: colorScheme.secondary),
                    ],
                  ),
                  if (note.content.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    RichNoteText(
                      note.content,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    _formatDate(note.updatedAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _badge(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(
    BuildContext context, {
    required double listBottomPadding,
  }) {
    final results = widget.noteController.search(_searchQuery);
    if (results.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: 'Sin resultados',
        subtitle:
            'No se encontraron notas que coincidan con "$_searchQuery".',
      );
    }
    return _buildNotesList(
      context,
      results,
      bottomPadding: listBottomPadding,
    );
  }

  // ─── Panel derecho (1/3) ─────────────────────────────────────────────────
  Widget _buildRightPanel(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final noteCtrl = widget.noteController;
    final subjects = widget.subjectController.subjects;

    final totalNotes = noteCtrl.totalNotes;
    final totalFolders = noteCtrl.totalFolders;
    final pinnedCount = noteCtrl.pinnedCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          const PanelHeader(icon: Icons.analytics_rounded, title: 'Resumen de Apuntes'),
          const SizedBox(height: 16),

          // Estadísticas
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer
                          .withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Totales',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _statItem(context,
                          icon: Icons.sticky_note_2_rounded,
                          value: '$totalNotes',
                          label: 'Notas'),
                      _statItem(context,
                          icon: Icons.folder_rounded,
                          value: '$totalFolders',
                          label: 'Carpetas'),
                      _statItem(context,
                          icon: Icons.push_pin_rounded,
                          value: '$pinnedCount',
                          label: 'Destacadas'),
                    ],
                  ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms, curve: Curves.easeOut)
              .slideY(begin: 0.1, end: 0, duration: 400.ms),
          const SizedBox(height: 16),

          // Distribución por materia
          if (subjects.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer
                            .withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Notas por Materia',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onPrimaryContainer,
                            ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...subjects.map((s) {
                      final count =
                          noteCtrl.noteCountForSubject(s.id);
                      final maxCount = subjects.fold<int>(
                        1,
                        (prev, sub) {
                          final c =
                              noteCtrl.noteCountForSubject(sub.id);
                          return c > prev ? c : prev;
                        },
                      );
                      final ratio = count / maxCount;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(s.icon,
                                    size: 13, color: s.color),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    s.name,
                                    style: const TextStyle(
                                        fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '$count',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: s.color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(4),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(
                                    begin: 0, end: ratio),
                                duration: const Duration(
                                    milliseconds: 700),
                                builder: (_, v, _) =>
                                    LinearProgressIndicator(
                                  value: v,
                                  minHeight: 6,
                                  backgroundColor: s.color
                                      .withValues(alpha: 0.15),
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(
                                          s.color),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(
                    duration: 400.ms,
                    delay: 100.ms,
                    curve: Curves.easeOut)
                .slideY(begin: 0.1, end: 0, duration: 400.ms),

          const SizedBox(height: 16),

          // Tarjeta motivacional
          _buildMotivationalCard(context, totalNotes, pinnedCount)
              .animate()
              .fadeIn(
                  duration: 400.ms,
                  delay: 200.ms,
                  curve: Curves.easeOut)
              .slideY(begin: 0.1, end: 0, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _statItem(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Icon(icon, color: colorScheme.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildMotivationalCard(
      BuildContext context, int totalNotes, int pinnedCount) {
    final colorScheme = Theme.of(context).colorScheme;
    late final String emoji;
    late final String title;
    late final String subtitle;

    if (totalNotes == 0) {
      emoji = '📝';
      title = '¡Empieza a anotar!';
      subtitle =
          'Tus primeros apuntes te ayudarán a recordar lo que más importa.';
    } else if (pinnedCount >= 3) {
      emoji = '⭐';
      title = '¡Excelente organización!';
      subtitle =
          'Tienes $pinnedCount notas importantes marcadas. ¡Sigue así!';
    } else {
      emoji = '💡';
      title = '¡Vas muy bien!';
      subtitle =
          'Llevas $totalNotes nota${totalNotes == 1 ? '' : 's'} registrada${totalNotes == 1 ? '' : 's'}. Sigue tomando apuntes.';
    }

    return Card(
      elevation: 0.5,
      color: colorScheme.primaryContainer.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onPrimaryContainer
                    .withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Ahora mismo';
    if (diff.inHours < 1) return 'Hace ${diff.inMinutes} min';
    if (diff.inDays < 1) {
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return 'Hoy $h:$m';
    }
    if (diff.inDays == 1) return 'Ayer';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
