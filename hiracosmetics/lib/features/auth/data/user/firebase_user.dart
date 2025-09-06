import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hiracosmetics/features/auth/domain/entities/user.dart';

class FirebaseUser extends User {
  const FirebaseUser({
    required int id,
    required String name,
    required String email,
    String? password,
    String? role,
    bool isAuthenticated = false,
  }) : super(
          id: id,
          name: name,
          email: email,
          password: password,
          role: role,
          isAuthenticated: isAuthenticated,
        );

  factory FirebaseUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return FirebaseUser(
      id: data?['id'] as int? ?? 0,
      name: data?['name'] as String? ?? '',
      email: data?['email'] as String? ?? '',
      role: data?['role'] as String?,
    );
  }

  Map<String, dynamic> toDoc() {
    return {
      'id': id,
      'name': name,
      'email': email,
      if (role != null) 'role': role,
    };
  }

  factory FirebaseUser.fromEntity(User user) {
    return FirebaseUser(
      id: user.id ?? 0,
      name: user.name ?? "",
      email: user.email ?? "",
      password: user.password,
      role: user.role,
      isAuthenticated: user.isAuthenticated,
    );
  }
}
