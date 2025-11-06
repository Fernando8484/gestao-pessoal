import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import '../db/app_database.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AppDatabase _db = AppDatabase();
  UserModel? user;
  bool loading = false;

  /// Registra um novo usuário
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String securityQuestion,
    required String securityAnswer,
  }) async {
    loading = true;
    notifyListeners();

    // Verifica se o email já existe
    final exists = await _db.getUserByEmail(email);
    if (exists != null) {
      loading = false;
      notifyListeners();
      return 'Email já cadastrado';
    }

    final salt = _generateSalt();
    final hash = _hash(password, salt);
    final ansHash = _hash(securityAnswer, salt);

    final u = UserModel(
      name: name,
      email: email,
      passwordHash: hash,
      salt: salt,
      securityQuestion: securityQuestion,
      securityAnswerHash: ansHash,
    );

    await _db.insertUser(u);

    loading = false;
    notifyListeners();
    return null; // sucesso
  }

  /// Login do usuário
  Future<String?> login(String email, String password) async {
    loading = true;
    notifyListeners();

    final u = await _db.getUserByEmail(email);
    if (u == null) {
      loading = false;
      notifyListeners();
      return 'Usuário não encontrado';
    }

    final testHash = _hash(password, u.salt);
    if (testHash != u.passwordHash) {
      loading = false;
      notifyListeners();
      return 'Senha incorreta';
    }

    user = u;
    loading = false;
    notifyListeners();
    return null; // sucesso
  }

  /// Logout do usuário
  Future<void> logout() async {
    user = null;
    notifyListeners();
  }

  /// Recupera senha usando pergunta de segurança
  Future<String?> recoverBySecurityAnswer(
      String email, String answer, String newPassword) async {
    loading = true;
    notifyListeners();

    final u = await _db.getUserByEmail(email);
    if (u == null) {
      loading = false;
      notifyListeners();
      return 'Usuário não encontrado';
    }

    final ansHash = _hash(answer, u.salt);
    if (ansHash != u.securityAnswerHash) {
      loading = false;
      notifyListeners();
      return 'Resposta incorreta';
    }

    final newSalt = _generateSalt();
    final newHash = _hash(newPassword, newSalt);
    await _db.updateUserPassword(u.id!, newHash, newSalt);

    loading = false;
    notifyListeners();
    return null; // sucesso
  }

  /// Gera um salt aleatório
  String _generateSalt([int len = 16]) {
    final rnd = Random.secure();
    final bytes = List<int>.generate(len, (_) => rnd.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Criptografa uma string usando SHA256 + salt
  String _hash(String input, String salt) {
    final bytes = utf8.encode('$salt|$input');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
