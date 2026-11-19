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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'isCompleted': isCompleted,
      'subjectId': subjectId,
      'repeatOption': repeatOption.name,
    };
  }

  factory TasksModel.fromJson(Map<String, dynamic> json) {
    return TasksModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      dueDate: DateTime.parse(json['dueDate'] as String),
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      subjectId: json['subjectId'] as String,
      repeatOption: RepeatOption.values.firstWhere(
        (e) => e.name == json['repeatOption'],
        orElse: () => RepeatOption.none,
      ),
    );
  }
}
