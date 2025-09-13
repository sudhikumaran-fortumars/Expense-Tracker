class AppUser {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final double balance;

  AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.balance = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'balance': balance,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      photoUrl: json['photoUrl'],
      balance: json['balance']?.toDouble() ?? 0.0,
    );
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    double? balance,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      balance: balance ?? this.balance,
    );
  }
}
