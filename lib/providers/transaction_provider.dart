import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class TransactionProvider extends ChangeNotifier {
  final AppDatabase _db = AppDatabase();

  List<TransactionModel> transactions = [];
  List<CategoryModel> categories = [];
  List<CategoryModel> expenseCategories = [];
  List<CategoryModel> incomeCategories = [];

  bool loading = false;

  /// Carrega todas as categorias e transações
  Future<void> loadAll() async {
    loading = true;
    notifyListeners();

    categories = await _db.getCategories();
    expenseCategories = await _db.getExpenseCategories();
    incomeCategories = await _db.getIncomeCategories();
    transactions = await _db.getAllTransactions();

    loading = false;
    notifyListeners();
  }

  /// Adiciona uma nova transação (Receita ou Despesa)
  Future<void> addTransaction(TransactionModel t) async {
    await _db.insertTransaction(t);
    await loadAll();
  }

  /// Atualiza uma transação existente
  Future<void> updateTransaction(TransactionModel t) async {
    await _db.updateTransaction(t);
    await loadAll();
  }

  /// Remove uma transação pelo ID
  Future<void> removeTransaction(int id) async {
    await _db.deleteTransaction(id);
    await loadAll();
  }

  /// Adiciona uma nova categoria com cor personalizada
  Future<void> addCategory(CategoryModel c) async {
    await _db.insertCategory(c);
    await loadAll();
  }

  /// ✅ ADICIONAR ESTE MÉTODO - Remove uma categoria pelo ID
  Future<void> deleteCategory(int id) async {
    await _db.deleteCategory(id);
    await loadAll();
  }

  /// Total do saldo (Receitas - Despesas) em Mts
  double get totalBalance {
    double total = 0.0;
    for (var t in transactions) {
      total += t.isExpense ? -t.amount : t.amount;
    }
    return total;
  }

  /// Total de receitas em Mts
  double get totalIncome {
    double total = 0.0;
    for (var t in transactions) {
      if (!t.isExpense) total += t.amount;
    }
    return total;
  }

  /// Total de despesas em Mts
  double get totalExpense {
    double total = 0.0;
    for (var t in transactions) {
      if (t.isExpense) total += t.amount;
    }
    return total;
  }

  /// Lista apenas receitas
  List<TransactionModel> get incomeTransactions {
    return transactions.where((t) => !t.isExpense).toList();
  }

  /// Lista apenas despesas
  List<TransactionModel> get expenseTransactions {
    return transactions.where((t) => t.isExpense).toList();
  }

  /// Totais agrupados por categoria (para gráficos)
  Map<int, double> totalsByCategory({bool onlyExpenses = false}) {
    final Map<int, double> map = {};
    for (var t in transactions) {
      if (onlyExpenses && !t.isExpense) continue;
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    return map;
  }

  /// Busca categoria pelo ID
  CategoryModel getCategoryById(int id) {
    return categories.firstWhere(
          (c) => c.id == id,
      orElse: () => CategoryModel(id: id, name: 'Outros', color: '#9E9E9E'),
    );
  }
}