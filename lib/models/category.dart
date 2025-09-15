import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 2)
class Category {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final int color;
  
  @HiveField(3)
  final int iconCodePoint; // Store IconData as codePoint for Hive compatibility
  
  @HiveField(4)
  final bool isIncome; // true for income categories, false for expense categories

  Category({
    required this.id,
    required this.name,
    required this.color,
    required IconData icon,
    required this.isIncome,
  }) : iconCodePoint = icon.codePoint;

  // Getter for IconData
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons', fontPackage: null);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'icon': iconCodePoint,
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