class NoteFolderModel {
  final String id;
  final String name;
  final String subjectId;
  final DateTime createdAt;

  const NoteFolderModel({
    required this.id,
    required this.name,
    required this.subjectId,
    required this.createdAt,
  });

  NoteFolderModel copyWith({
    String? id,
    String? name,
    String? subjectId,
    DateTime? createdAt,
  }) {
    return NoteFolderModel(
      id: id ?? this.id,
      name: name ?? this.name,
      subjectId: subjectId ?? this.subjectId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subjectId': subjectId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory NoteFolderModel.fromJson(Map<String, dynamic> json) {
    return NoteFolderModel(
      id: json['id'] as String,
      name: json['name'] as String,
      subjectId: json['subjectId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class NoteModel {
  final String id;
  final String title;
  final String content;
  final String subjectId;
  final String? folderId; // null = nota suelta de la materia
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.subjectId,
    this.folderId,
    this.isPinned = false,
    required this.createdAt,
    required this.updatedAt,
  });

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    String? subjectId,
    Object? folderId = _sentinel, // usa sentinel para permitir null explícito
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      subjectId: subjectId ?? this.subjectId,
      folderId: folderId == _sentinel ? this.folderId : folderId as String?,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'subjectId': subjectId,
      'folderId': folderId,
      'isPinned': isPinned,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: (json['content'] as String?) ?? '',
      subjectId: json['subjectId'] as String,
      folderId: json['folderId'] as String?,
      isPinned: (json['isPinned'] as bool?) ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

// Valor centinela para diferenciar "no pasado" de "null explícito" en copyWith
const Object _sentinel = Object();
