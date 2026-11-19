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
}