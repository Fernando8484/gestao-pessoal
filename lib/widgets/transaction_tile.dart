import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel t;
  final CategoryModel? category;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.t,
    this.category,
    this.onDelete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Formatação de moeda em Meticais
    final fmt = NumberFormat.currency(locale: 'pt_BR', symbol: 'Mts ');
    final dt = DateTime.tryParse(t.date) ?? DateTime.now();

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: category != null ? Color(_hexToInt(category!.color)) : Colors.grey,
        child: Icon(
          t.isExpense ? Icons.arrow_upward : Icons.arrow_downward,
          color: Colors.white,
        ),
      ),
      title: Text(
        t.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${DateFormat('dd MMM yyyy').format(dt)}${category != null ? ' • ${category!.name}' : ''}',
        style: const TextStyle(color: Colors.grey),
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${t.isExpense ? '-' : '+'}${fmt.format(t.amount.abs())}',
            style: TextStyle(
              color: t.isExpense ? Colors.red.shade700 : Colors.green.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (onDelete != null)
            GestureDetector(
              onTap: onDelete,
              child: const Padding(
                padding: EdgeInsets.only(top: 4.0),
                child: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: Colors.grey,
                ),
              ),
            ),
        ],
      ),
    );
  }

  int _hexToInt(String hex) {
    String cleaned = hex.replaceAll('#', '');
    if (cleaned.length == 6) cleaned = 'FF$cleaned';
    return int.parse(cleaned, radix: 16);
  }
}
