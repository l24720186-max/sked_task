import 'package:flutter/material.dart';

class SubjectModel {
  final String id;
  final String name;
  final String teacher;
  final Color color;
  final IconData icon;

  SubjectModel({
    required this.id,
    required this.name,
    this.teacher = '',
    required this.color,
    this.icon = Icons.book_rounded,
  });

  SubjectModel copyWith({
    String? id,
    String? name,
    String? teacher,
    Color? color,
    IconData? icon,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      teacher: teacher ?? this.teacher,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'teacher': teacher,
      'color': color.toARGB32(),
      'icon': icon.codePoint,
    };
  }

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['id'] as String,
      name: json['name'] as String,
      teacher: (json['teacher'] as String?) ?? '',
      color: Color(json['color'] as int),
      icon: _iconFromCodePoint(json['icon'] as int),
    );
  }

  static IconData _iconFromCodePoint(int codePoint) {
    // ignore: non_const_argument_for_const_parameter
    return IconData(codePoint, fontFamily: 'MaterialIcons');
  }
}
