import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 3)
class AppUser {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String email;
  
  @HiveField(2)
  final String name;
  
  @HiveField(3)
  final String? photoUrl;
  
  @HiveField(4)
  final double balance;
  
  @HiveField(5)
  final String? password; // For local authentication
  
  @HiveField(6)
  final DateTime createdAt;
  
  @HiveField(7)
  final DateTime? lastLoginAt;

  AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.balance = 0.0,
    this.password,
    required this.createdAt,
    this.lastLoginAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'balance': balance,
      'password': password,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      photoUrl: json['photoUrl'],
      balance: json['balance']?.toDouble() ?? 0.0,
      password: json['password'],
      createdAt: DateTime.parse(json['createdAt']),
      lastLoginAt: json['lastLoginAt'] != null ? DateTime.parse(json['lastLoginAt']) : null,
    );
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    double? balance,
    String? password,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      balance: balance ?? this.balance,
      password: password ?? this.password,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
}
