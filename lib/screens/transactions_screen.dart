import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import '../models/category_model.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  DateTime? from;
  DateTime? to;
  String _filter = 'Todas'; // 'Todas', 'Receitas', 'Despesas'

  bool _inRange(DateTime dt) {
    if (from != null && dt.isBefore(from!)) return false;
    if (to != null && dt.isAfter(to!)) return false;
    return true;
  }

  Future<void> _pickFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: from ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => from = picked);
  }

  Future<void> _pickTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: to ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => to = picked);
  }

  Future<void> _generatePdf(List txs, categories) async {
    final pdf = pw.Document();
    final fmt = NumberFormat.currency(locale: 'pt_BR', symbol: 'Mts ');
    final dateFmt = DateFormat('dd/MM/yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Relatório de Transações',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.Text(
              'Período: ${from != null ? dateFmt.format(from!) : "Início"}  -  ${to != null ? dateFmt.format(to!) : "Fim"}',
            ),
            pw.Text('Filtro: $_filter'),
            pw.SizedBox(height: 12),
            pw.Table.fromTextArray(
              headers: ['Data', 'Título', 'Categoria', 'Tipo', 'Valor'],
              data: txs.map((t) {
                final dt = DateTime.tryParse(t.date) ?? DateTime.now();
                final cat = categories.firstWhere(
                      (c) => c.id == t.categoryId,
                  orElse: () => CategoryModel(
                    id: t.categoryId,
                    name: 'Outros',
                    color: '#9E9E9E',
                  ),
                );
                return [
                  dateFmt.format(dt),
                  t.title,
                  cat.name,
                  t.isExpense ? 'Despesa' : 'Receita',
                  fmt.format(t.amount),
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Total de receitas: ${fmt.format(txs.where((t) => !t.isExpense).fold(0.0, (p, n) => p + (n.amount as double)))}',
            ),
            pw.Text(
              'Total de despesas: ${fmt.format(txs.where((t) => t.isExpense).fold(0.0, (p, n) => p + (n.amount as double)))}',
            ),
            pw.Text(
              'Saldo: ${fmt.format(txs.fold(0.0, (p, n) => p + (n.isExpense ? -n.amount : n.amount)))}',
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TransactionProvider>();

    // Filtrar por tipo
    List txs;
    if (_filter == 'Receitas') {
      txs = prov.incomeTransactions;
    } else if (_filter == 'Despesas') {
      txs = prov.expenseTransactions;
    } else {
      txs = prov.transactions;
    }

    final cats = prov.categories;

    // Filtrar por data
    final displayed = (from == null && to == null)
        ? txs
        : txs.where((t) {
      final dt = DateTime.tryParse(t.date) ?? DateTime.now();
      return _inRange(dt);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transações'),
        centerTitle: true,
      ),
      body: prov.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // 🎚️ Filtro Tipo
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Todas', label: Text('Todas')),
                ButtonSegment(
                  value: 'Receitas',
                  label: Text('Receitas'),
                  icon: Icon(Icons.arrow_downward, size: 16, color: Colors.green),
                ),
                ButtonSegment(
                  value: 'Despesas',
                  label: Text('Despesas'),
                  icon: Icon(Icons.arrow_upward, size: 16, color: Colors.red),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (Set<String> selected) {
                setState(() {
                  _filter = selected.first;
                });
              },
            ),
          ),

          // 📅 Filtro de data
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickFrom,
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      from == null
                          ? 'Data início'
                          : DateFormat('dd/MM/yyyy').format(from!),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTo,
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      to == null
                          ? 'Data fim'
                          : DateFormat('dd/MM/yyyy').format(to!),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => setState(() {
                    from = null;
                    to = null;
                  }),
                  icon: const Icon(Icons.clear),
                  tooltip: 'Limpar filtro',
                ),
                IconButton(
                  onPressed: () => _generatePdf(displayed, cats),
                  icon: const Icon(Icons.picture_as_pdf),
                  tooltip: 'Gerar PDF',
                ),
              ],
            ),
          ),

          // 📊 Resumo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          displayed.length.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text(
                          'Receitas',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          NumberFormat.currency(
                            locale: 'pt_BR',
                            symbol: 'Mts ',
                          ).format(
                            displayed
                                .where((t) => !t.isExpense)
                                .fold(0.0, (p, n) => p + n.amount),
                          ),
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text(
                          'Despesas',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          NumberFormat.currency(
                            locale: 'pt_BR',
                            symbol: 'Mts ',
                          ).format(
                            displayed
                                .where((t) => t.isExpense)
                                .fold(0.0, (p, n) => p + n.amount),
                          ),
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 📝 Lista de transações
          Expanded(
            child: displayed.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma transação encontrada',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: displayed.length,
              itemBuilder: (context, i) {
                final t = displayed[i];
                final cat = cats.firstWhere(
                      (c) => c.id == t.categoryId,
                  orElse: () => CategoryModel(
                    id: t.categoryId,
                    name: 'Outros',
                    color: '#9E9E9E',
                  ),
                );
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  child: TransactionTile(
                    t: t,
                    category: cat,
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/add',
                      arguments: t,
                    ),
                    onDelete: () => prov.removeTransaction(t.id!),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}