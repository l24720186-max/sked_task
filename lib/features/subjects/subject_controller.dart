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

    await Future.delayed(const Duration(milliseconds: 200));

    _subjects = []; // Estado inicial sin datos precargados

    _isLoading = false;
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