import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  double _amount = 0.0;
  bool _isExpense = true;
  int? _categoryId;
  DateTime _date = DateTime.now();
  bool _isEdit = false;
  TransactionModel? _editing;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg is TransactionModel && !_isEdit) {
      _isEdit = true;
      _editing = arg;
      _title = arg.title;
      _amount = arg.amount;
      _isExpense = arg.isExpense;
      _categoryId = arg.categoryId;
      _date = DateTime.tryParse(arg.date) ?? DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TransactionProvider>();

    // Filtrar categorias baseado no tipo (receita ou despesa)
    final categories = _isExpense ? prov.expenseCategories : prov.incomeCategories;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Editar transação' : 'Nova transação'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // TOGGLE: Receita ou Despesa
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Tipo de Transação',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: !_isExpense
                                    ? Colors.green
                                    : Colors.grey[300],
                                foregroundColor: !_isExpense
                                    ? Colors.white
                                    : Colors.black54,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _isExpense = false;
                                  _categoryId = null; // Resetar categoria
                                });
                              },
                              icon: const Icon(Icons.arrow_downward),
                              label: const Text('Receita'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isExpense
                                    ? Colors.red
                                    : Colors.grey[300],
                                foregroundColor: _isExpense
                                    ? Colors.white
                                    : Colors.black54,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _isExpense = true;
                                  _categoryId = null; // Resetar categoria
                                });
                              },
                              icon: const Icon(Icons.arrow_upward),
                              label: const Text('Despesa'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Título
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                onSaved: (v) => _title = v!.trim(),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Digite um título' : null,
              ),
              const SizedBox(height: 16),

              // Valor
              TextFormField(
                initialValue: _amount == 0.0 ? '' : _amount.toString(),
                decoration: const InputDecoration(
                  labelText: 'Valor',
                  prefixText: 'Mts ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                onSaved: (v) =>
                _amount = double.tryParse(v!.replaceAll(',', '.')) ?? 0.0,
                validator: (v) {
                  final val = double.tryParse(v?.replaceAll(',', '.') ?? '');
                  if (val == null || val <= 0) return 'Digite um valor válido';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Categoria
              DropdownButtonFormField<int>(
                value: _categoryId,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: categories
                    .map((c) => DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _hexToColor(c.color),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(c.name),
                    ],
                  ),
                ))
                    .toList(),
                onChanged: (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Escolha uma categoria' : null,
              ),
              const SizedBox(height: 16),

              // Data
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Data'),
                  subtitle: Text(DateFormat('dd/MM/yyyy').format(_date)),
                  trailing: TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                    child: const Text('Alterar'),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botão Salvar
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      final model = TransactionModel(
                        id: _isEdit ? _editing!.id : null,
                        title: _title,
                        amount: _amount,
                        isExpense: _isExpense,
                        categoryId: _categoryId!,
                        date: _date.toIso8601String(),
                      );
                      if (_isEdit) {
                        await prov.updateTransaction(model);
                      } else {
                        await prov.addTransaction(model);
                      }
                      if (mounted) Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: Text(
                    _isEdit ? 'Salvar alterações' : 'Adicionar',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _hexToColor(String hex) {
    var h = hex.replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    return Color(int.parse(h, radix: 16));
  }
}