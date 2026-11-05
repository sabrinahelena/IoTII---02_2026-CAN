import 'package:firebase_auth/firebase_auth.dart';

/// Pessoa logada no app. Os dados vêm do Firebase Auth — a senha nunca
/// passa pelo app além do momento do login/cadastro.
class UserModel {
  final String uid;
  final String name;
  final String email;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
  });

  factory UserModel.fromFirebase(User user) {
    return UserModel(
      uid: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
    );
  }
}
