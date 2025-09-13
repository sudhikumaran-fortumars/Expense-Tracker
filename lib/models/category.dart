import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final int color;
  final IconData icon;
  final bool isIncome; // true for income categories, false for expense categories

  Category({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
    required this.isIncome,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'icon': icon.codePoint,
      'isIncome': isIncome,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
      color: json['color'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons', fontPackage: null),
      isIncome: json['isIncome'] ?? false,
    );
  }

  Category copyWith({
    String? id,
    String? name,
    int? color,
    IconData? icon,
    bool? isIncome,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isIncome: isIncome ?? this.isIncome,
    );
  }
}