import 'package:hiracosmetics/features/auth/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.password,
    required super.role,
    super.isPaid,
  });

  /// Create UserModel from JSON returned by backend
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['username'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      isPaid: (json['is_paid'] == 1 || json['is_paid'] == true),
    );
  }

  /// Convert UserModel to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': super.id,
      'username': super.name,
      'email': super.email,
      'role': super.role,
      'is_paid': super.isPaid ? 1 : 0,
    };
  }

  /// Copy with new values
  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    bool? isPaid,
    String? password,
  }) {
    return UserModel(
      id: id ?? super.id,
      name: name ?? super.name,
      email: email ?? super.email,
      role: role ?? super.role,
      isPaid: isPaid ?? super.isPaid,
      password: password ?? super.password,
    );
  }

  /// Convert from base User entity
  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      isPaid: user.isPaid,
      password: user.password,
    );
  }
}
