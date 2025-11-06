class CategoryModel {
  int? id;
  String name;
  String color;
  bool isExpenseCategory; // true = despesa, false = receita

  CategoryModel({
    this.id,
    required this.name,
    required this.color,
    this.isExpenseCategory = true,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'color': color,
      'isExpenseCategory': isExpenseCategory ? 1 : 0,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      color: map['color'] as String? ?? '#9E9E9E',
      isExpenseCategory: (map['isExpenseCategory'] as int?) == 1,
    );
  }
}