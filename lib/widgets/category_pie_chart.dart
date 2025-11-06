import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../models/category_model.dart';

class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TransactionProvider>();
    final totals = prov.totalsByCategory(); // método no provider
    final cats = prov.categories;

    // cria lista apenas com categorias que têm valor > 0
    final entries = <MapEntry<int, double>>[];
    for (var e in totals.entries) {
      if (e.value > 0) entries.add(e);
    }

    if (entries.isEmpty) {
      return const Center(
        child: Text(
          'Sem dados para gráfico',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // soma total de valores
    double sum = entries.fold(0.0, (p, n) => p + n.value);

    // cria as seções do gráfico
    final sections = entries.map((e) {
      final cat = cats.firstWhere(
            (c) => c.id == e.key,
        orElse: () => CategoryModel(
          id: e.key,
          name: 'Outros',
          color: '#9E9E9E',
        ),
      );
      final value = e.value;
      final percent = value / sum * 100;
      final color = _hexToColor(cat.color);
      return PieChartSectionData(
        value: value,
        title: '${percent.toStringAsFixed(0)}%',
        color: color,
        radius: 60,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      );
    }).toList();

    // layout: gráfico à direita, distribuição à esquerda
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lista com legendas e valores (à esquerda)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: entries.map((e) {
                final cat = cats.firstWhere(
                      (c) => c.id == e.key,
                  orElse: () => CategoryModel(
                    id: e.key,
                    name: 'Outros',
                    color: '#9E9E9E',
                  ),
                );
                final value = e.value;
                final percent = (value / sum * 100).toStringAsFixed(1);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: _hexToColor(cat.color),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          cat.name,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        '$percent%',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          // gráfico à direita
          Expanded(
            child: SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 30,
                  sectionsSpace: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // converte string "#RRGGBB" em cor Flutter
  Color _hexToColor(String hex) {
    var h = hex.replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    return Color(int.parse(h, radix: 16));
  }
}
