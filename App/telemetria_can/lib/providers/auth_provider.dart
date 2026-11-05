import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/models/user_model.dart';

enum AuthStatus { loggedOut, loggedIn }

/// Login, cadastro e logout usando o Firebase Auth (e-mail/senha), no mesmo
/// projeto Firebase em que o ESP32 grava a telemetria.
class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    // O Firebase lembra a sessão entre aberturas do app; isso mantém o
    // provider sincronizado (inclusive se a sessão expirar).
    _subscription = _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  final _auth = FirebaseAuth.instance;
  late final StreamSubscription<User?> _subscription;

  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  AuthStatus get status => _currentUser != null ? AuthStatus.loggedIn : AuthStatus.loggedOut;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  void _onAuthStateChanged(User? user) {
    _currentUser = user != null ? UserModel.fromFirebase(user) : null;
    notifyListeners();
  }

  /// Tenta logar. Retorna null se deu certo, ou uma mensagem de erro
  /// pronta pra mostrar na tela se as credenciais estiverem erradas.
  Future<String?> login({required String email, required String password}) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Preencha e-mail e senha.';
    }

    return _run(() async {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    });
  }

  /// Cadastra uma pessoa nova. Retorna null se deu certo, ou uma mensagem
  /// de erro (ex: e-mail já cadastrado).
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      return 'Preencha todos os campos.';
    }
    if (password.length < 6) {
      return 'A senha precisa ter pelo menos 6 caracteres.';
    }

    return _run(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(name.trim());
      await user.reload();
      // authStateChanges não dispara de novo só por mudar o nome.
      _onAuthStateChanged(_auth.currentUser);
    });
  }

  /// Envia o e-mail de redefinição de senha do Firebase.
  Future<String?> sendPasswordReset(String email) async {
    if (email.trim().isEmpty) {
      return 'Informe seu e-mail.';
    }
    return _run(() => _auth.sendPasswordResetEmail(email: email.trim()));
  }

  Future<void> logout() => _auth.signOut();

  Future<String?> _run(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (e) {
      return _messageFor(e);
    } catch (_) {
      return 'Algo deu errado. Tente novamente.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      // O Firebase não diz qual dos dois está errado (proteção contra
      // descoberta de e-mails), então a mensagem também não diz.
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'E-mail ou senha incorretos.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'email-already-in-use':
        return 'Esse e-mail já está cadastrado.';
      case 'weak-password':
        return 'Senha fraca. Use pelo menos 6 caracteres.';
      case 'user-disabled':
        return 'Essa conta foi desativada.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde um pouco e tente de novo.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Não foi possível concluir (${e.code}).';
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
