import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int? id;
  final String? name;
  final String? email;
  final String? password;
  final String? role;
  final bool isAuthenticated;
  final bool isPaid;

  const User({
    this.id,
    this.name,
    this.email,
    this.role,
    this.password,
    this.isAuthenticated = false,
    this.isPaid = false,
  });

  @override
  List<Object?> get props => [id, name, email, role, isAuthenticated, password, isPaid];
}
