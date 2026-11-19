enum RepeatOption { none, daily, weekly, monthly }

class TasksModel {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  bool isCompleted;
  final String subjectId;
  final RepeatOption repeatOption;

  TasksModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.isCompleted = false,
    required this.subjectId,
    this.repeatOption = RepeatOption.none,
  });

  void toggleCompleted() {
    isCompleted = !isCompleted;
  }
}