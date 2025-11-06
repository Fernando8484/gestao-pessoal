class UserModel {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final String securityQuestion;
  final String securityAnswerHash;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.securityQuestion,
    required this.securityAnswerHash,
  });

  /// Converte o objeto em mapa para salvar no banco
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'salt': salt,
      'securityQuestion': securityQuestion,
      'securityAnswerHash': securityAnswerHash,
    };
    if (id != null) {
      map['id'] = id!.toString(); // sempre string para compatibilidade
    }
    return map;
  }

  /// Cria um objeto a partir de um mapa do banco
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: int.tryParse(map['id'].toString()), // garante compatibilidade
      name: map['name'] as String,
      email: map['email'] as String,
      passwordHash: map['passwordHash'] as String,
      salt: map['salt'] as String,
      securityQuestion: map['securityQuestion'] as String,
      securityAnswerHash: map['securityAnswerHash'] as String,
    );
  }
}
