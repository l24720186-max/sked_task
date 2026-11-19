import 'package:flutter/material.dart';

import 'tasks_model.dart';

enum DateFilterOption { all, today, thisWeek, custom }

class TaskController extends ChangeNotifier {
  List<TasksModel> _tasks = [];
  bool _isLoading = false;

  String _currentFilter = 'TODAS';
  String? _selectedSubjectId;
  DateFilterOption _dateFilterOption = DateFilterOption.all;
  DateTime? _customSelectedDate;

  List<TasksModel> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String get currentFilter => _currentFilter;
  String? get selectedSubjectId => _selectedSubjectId;
  DateFilterOption get dateFilterOption => _dateFilterOption;
  DateTime? get customSelectedDate => _customSelectedDate;

  /// Retorna la lista unificada y limpia de materias disponibles en las tareas
  List<String> get availableSubjectIds {
    final subjects = _tasks
        .map((t) => t.subjectId.trim())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    subjects.sort();
    return subjects;
  }

  /// Retorna las tareas filtradas por estado, materia y rango de fechas
  List<TasksModel> get filteredTasks {
    return _tasks.where((task) {
      // 1. Filtro por Estado (Pendientes / Completadas)
      if (_currentFilter == 'PENDIENTES' && task.isCompleted) return false;
      if (_currentFilter == 'COMPLETADAS' && !task.isCompleted) return false;

      // 2. Filtro por Materia (Con comparación limpia mediante trim)
      if (_selectedSubjectId != null &&
          _selectedSubjectId != 'TODAS' &&
          _selectedSubjectId!.trim().isNotEmpty) {
        if (task.subjectId.trim() != _selectedSubjectId!.trim()) {
          return false;
        }
      }

      // 3. Filtro por Fecha
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final taskDate = DateTime(
        task.dueDate.year,
        task.dueDate.month,
        task.dueDate.day,
      );

      if (_dateFilterOption == DateFilterOption.today) {
        if (taskDate != today) return false;
      } else if (_dateFilterOption == DateFilterOption.thisWeek) {
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        if (taskDate.isBefore(startOfWeek) || taskDate.isAfter(endOfWeek)) {
          return false;
        }
      } else if (_dateFilterOption == DateFilterOption.custom &&
          _customSelectedDate != null) {
        final selectedDay = DateTime(
          _customSelectedDate!.year,
          _customSelectedDate!.month,
          _customSelectedDate!.day,
        );
        if (taskDate != selectedDay) return false;
      }

      return true;
    }).toList();
  }

  void setFilter(String filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void setSubjectFilter(String? subjectId) {
    _selectedSubjectId = subjectId;
    notifyListeners();
  }

  void setDateFilter(DateFilterOption option, {DateTime? customDate}) {
    _dateFilterOption = option;
    _customSelectedDate = customDate;
    notifyListeners();
  }

  void resetFilters() {
    _currentFilter = 'TODAS';
    _selectedSubjectId = null;
    _dateFilterOption = DateFilterOption.all;
    _customSelectedDate = null;
    notifyListeners();
  }

  // MÉTIRCAS Y ESTADÍSTICAS
  int get totalTasksCount => _tasks.length;
  int get completedTasksCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingTasksCount => _tasks.where((t) => !t.isCompleted).length;

  double get completionPercentage {
    if (_tasks.isEmpty) return 0.0;
    return (completedTasksCount / totalTasksCount) * 100;
  }

  int get thisWeekTasksCount {
    final now = DateTime.now();
    final startOfThisWeek = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );
    return _tasks
        .where(
          (t) => t.dueDate.isAfter(
            startOfThisWeek.subtract(const Duration(seconds: 1)),
          ),
        )
        .length;
  }

  int get lastWeekTasksCount {
    final now = DateTime.now();
    final startOfThisWeek = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );
    final startOfLastWeek = startOfThisWeek.subtract(const Duration(days: 7));

    return _tasks.where((t) {
      return t.dueDate.isAfter(
            startOfLastWeek.subtract(const Duration(seconds: 1)),
          ) &&
          t.dueDate.isBefore(startOfThisWeek);
    }).length;
  }

  Future<void> fetchTasks() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 200));

    _isLoading = false;
    notifyListeners();
  }

  void addTask(TasksModel newTask) {
    _tasks.add(newTask);
    notifyListeners();
  }

  void toggleTaskStatus(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final task = _tasks[index];
      final wasCompleted = task.isCompleted;
      task.toggleCompleted();

      if (!wasCompleted &&
          task.isCompleted &&
          task.repeatOption != RepeatOption.none) {
        DateTime nextDueDate = task.dueDate;

        if (task.repeatOption == RepeatOption.daily) {
          nextDueDate = task.dueDate.add(const Duration(days: 1));
        } else if (task.repeatOption == RepeatOption.weekly) {
          nextDueDate = task.dueDate.add(const Duration(days: 7));
        } else if (task.repeatOption == RepeatOption.monthly) {
          nextDueDate = DateTime(
            task.dueDate.year,
            task.dueDate.month + 1,
            task.dueDate.day,
          );
        }

        _tasks.add(
          TasksModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: task.title,
            description: task.description,
            dueDate: nextDueDate,
            isCompleted: false,
            subjectId: task.subjectId,
            repeatOption: task.repeatOption,
          ),
        );
      }

      notifyListeners();
    }
  }

  void updateTask(TasksModel updatedTask) {
    final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  void setTasks(List<TasksModel> newTasks) {
    _tasks = List.from(newTasks);
    notifyListeners();
  }

  void clear() {
    _tasks.clear();
    notifyListeners();
  }
}
