import 'package:flutter/material.dart';
import 'note_model.dart';

class NoteController extends ChangeNotifier {
  final List<NoteFolderModel> _folders = [];
  final List<NoteModel> _notes = [];

  List<NoteFolderModel> get folders => List.unmodifiable(_folders);
  List<NoteModel> get notes => List.unmodifiable(_notes);

  // ─── Getters de estadísticas ───────────────────────────────────────────────

  int get totalNotes => _notes.length;
  int get totalFolders => _folders.length;
  int get pinnedCount => _notes.where((n) => n.isPinned).count;

  // ─── Filtros ───────────────────────────────────────────────────────────────

  List<NoteFolderModel> getFoldersForSubject(String subjectId) =>
      _folders.where((f) => f.subjectId == subjectId).toList();

  List<NoteModel> getNotesForSubject(String subjectId) =>
      _notes.where((n) => n.subjectId == subjectId).toList();

  List<NoteModel> getNotesForFolder(String folderId) =>
      _notes.where((n) => n.folderId == folderId).toList();

  List<NoteModel> getLooseNotesForSubject(String subjectId) =>
      _notes.where((n) => n.subjectId == subjectId && n.folderId == null).toList();

  int noteCountForSubject(String subjectId) =>
      _notes.where((n) => n.subjectId == subjectId).length;

  List<NoteModel> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(_notes);
    return _notes
        .where((n) =>
            n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q))
        .toList();
  }

  List<NoteModel> filterBy({String? subjectId, String? folderId}) {
    return _notes.where((n) {
      final matchSubject = subjectId == null || n.subjectId == subjectId;
      final matchFolder = folderId == null || n.folderId == folderId;
      return matchSubject && matchFolder;
    }).toList();
  }

  // ─── CRUD Carpetas ─────────────────────────────────────────────────────────

  void addFolder(NoteFolderModel folder) {
    _folders.add(folder);
    notifyListeners();
  }

  void renameFolder(String folderId, String newName) {
    final index = _folders.indexWhere((f) => f.id == folderId);
    if (index != -1) {
      _folders[index] = _folders[index].copyWith(name: newName);
      notifyListeners();
    }
  }

  /// Elimina la carpeta y desvincula sus notas (folderId → null).
  void deleteFolder(String folderId) {
    _folders.removeWhere((f) => f.id == folderId);
    for (int i = 0; i < _notes.length; i++) {
      if (_notes[i].folderId == folderId) {
        _notes[i] = _notes[i].copyWith(folderId: null);
      }
    }
    notifyListeners();
  }

  // ─── CRUD Notas ────────────────────────────────────────────────────────────

  void addNote(NoteModel note) {
    _notes.add(note);
    notifyListeners();
  }

  void updateNote(NoteModel updated) {
    final index = _notes.indexWhere((n) => n.id == updated.id);
    if (index != -1) {
      _notes[index] = updated;
      notifyListeners();
    }
  }

  void deleteNote(String noteId) {
    _notes.removeWhere((n) => n.id == noteId);
    notifyListeners();
  }

  void togglePin(String noteId) {
    final index = _notes.indexWhere((n) => n.id == noteId);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(isPinned: !_notes[index].isPinned);
      notifyListeners();
    }
  }

  void setFoldersAndNotes({
    required List<NoteFolderModel> folders,
    required List<NoteModel> notes,
  }) {
    _folders.clear();
    _folders.addAll(folders);
    _notes.clear();
    _notes.addAll(notes);
    notifyListeners();
  }

  void clear() {
    _folders.clear();
    _notes.clear();
    notifyListeners();
  }
}

// Extensión de utilidad
extension _Count<T> on Iterable<T> {
  int get count => fold(0, (acc, _) => acc + 1);
}
