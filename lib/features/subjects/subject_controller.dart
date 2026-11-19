import 'package:flutter/material.dart';
import 'subject_model.dart';

class SubjectController extends ChangeNotifier {
  List<SubjectModel> _subjects = [];
  bool _isLoading = false;

  List<SubjectModel> get subjects => _subjects;
  bool get isLoading => _isLoading;

  Future<void> fetchSubjects() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 100));

    // Si no hay datos cargados, inicializa lista vacía
    _subjects = List.from(_subjects);

    _isLoading = false;
    notifyListeners();
  }

  void setSubjects(List<SubjectModel> newSubjects) {
    _subjects = List.from(newSubjects);
    notifyListeners();
  }

  void clear() {
    _subjects.clear();
    notifyListeners();
  }

  SubjectModel? getSubjectById(String id) {
    try {
      return _subjects.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  void addSubject(SubjectModel subject) {
    _subjects.add(subject);
    notifyListeners();
  }

  void updateSubject(SubjectModel updatedSubject) {
    final index = _subjects.indexWhere((s) => s.id == updatedSubject.id);
    if (index != -1) {
      _subjects[index] = updatedSubject;
      notifyListeners();
    }
  }

  void deleteSubject(String id) {
    _subjects.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}
