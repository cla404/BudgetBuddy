import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String name;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, email, name, createdAt];
}

class AuthResult extends Equatable {
  const AuthResult({required this.user, required this.token});

  final User user;
  final String token;

  @override
  List<Object?> get props => [user, token];
}
