import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/balance_card.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/category_pie_chart.dart';
import '../models/category_model.dart';
import '../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filter = 'Todas'; // 'Todas', 'Receitas', 'Despesas'

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TransactionProvider>();
    final auth = context.watch<AuthProvider>();

    if (auth.user == null) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/login'));
      return const SizedBox.shrink();
    }

    // Filtrar transações
    List transactions;
    if (_filter == 'Receitas') {
      transactions = prov.incomeTransactions;
    } else if (_filter == 'Despesas') {
      transactions = prov.expenseTransactions;
    } else {
      transactions = prov.transactions;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finanças'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => Navigator.pushNamed(context, '/report'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: auth.logout,
          ),
        ],
      ),
      body: prov.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: prov.loadAll,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            // 💰 Saldo e Receitas/Despesas
            const BalanceCard(),

            // 🎚️ Filtro
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'Todas', label: Text('Todas')),
                        ButtonSegment(value: 'Receitas', label: Text('Receitas'), icon: Icon(Icons.arrow_downward, size: 16)),
                        ButtonSegment(value: 'Despesas', label: Text('Despesas'), icon: Icon(Icons.arrow_upward, size: 16)),
                      ],
                      selected: {_filter},
                      onSelectionChanged: (Set<String> selected) {
                        setState(() {
                          _filter = selected.first;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 📊 Gráfico de categorias
            if (_filter == 'Todas' || _filter == 'Despesas')
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Row(
                  children: [
                    const Text(
                      'Despesas por categoria',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/transactions'),
                      child: const Text('Ver todas'),
                    ),
                  ],
                ),
              ),
            if (_filter == 'Todas' || _filter == 'Despesas')
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: CategoryPieChart(),
              ),
            const SizedBox(height: 16),

            // 📝 Transações
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Transações recentes',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            ...transactions.take(10).map((t) {
              final cat = prov.getCategoryById(t.categoryId);
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: TransactionTile(
                  t: t,
                  category: cat,
                  onTap: () => Navigator.pushNamed(context, '/add', arguments: t),
                  onDelete: () => prov.removeTransaction(t.id!),
                ),
              );
            }).toList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/'),
                icon: const Icon(Icons.home),
              ),
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/transactions'),
                icon: const Icon(Icons.list),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/categories'),
                icon: const Icon(Icons.category),
              ),
            ],
          ),
        ),
      ),
    );
  }
}