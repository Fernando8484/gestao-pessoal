class TransactionModel {
  int? id;
  String title;
  double amount;
  bool isExpense; // true => despesa, false => receita
  int categoryId;
  String date; // ISO 8601 string

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.categoryId,
    required this.date,
  });

  /// Converte o objeto em mapa para salvar no banco
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'amount': amount,
      'isExpense': isExpense ? 1 : 0,
      'categoryId': categoryId,
      'date': date,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Cria um objeto a partir de um mapa do banco
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      isExpense: (map['isExpense'] as int) == 1,
      categoryId: map['categoryId'] as int,
      date: map['date'] as String,
    );
  }
}
