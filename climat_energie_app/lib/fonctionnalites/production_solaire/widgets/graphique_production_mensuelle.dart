import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../socle/theme/theme_application.dart';

class GraphiqueProductionMensuelle extends StatelessWidget {
  const GraphiqueProductionMensuelle({
    super.key,
    required this.productionMensuelleKwh,
  });

  final Map<int, double> productionMensuelleKwh;

  static const List<String> _moisCourts = [
    'Jan',
    'Fév',
    'Mar',
    'Avr',
    'Mai',
    'Jun',
    'Jul',
    'Aoû',
    'Sep',
    'Oct',
    'Nov',
    'Déc',
  ];

  static const List<String> _moisComplets = [
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];

  @override
  Widget build(BuildContext context) {
    final valeurs = List.generate(
      12,
      (index) => productionMensuelleKwh[index + 1] ?? 0.0,
    );
    final valeurMax = valeurs.fold<double>(0.0, math.max);
    final plafondY = valeurMax <= 0 ? 100.0 : (valeurMax * 1.18);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'Production mensuelle estimée (kWh)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: ThemeApplication.texte,
                ),
              ),
            ),
            SizedBox(
              height: 230,
              child: BarChart(
                BarChartData(
                  maxY: plafondY,
                  minY: 0,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => ThemeApplication.texte,
                      getTooltipItem: (group, _, rod, _) {
                        final moisIndex = group.x;
                        return BarTooltipItem(
                          '${_moisComplets[moisIndex]}\n${rod.toY.round()} kWh',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                  ),
                  gridData: const FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (valeur, meta) {
                          final index = valeur.toInt();
                          if (index < 0 || index >= _moisCourts.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              _moisCourts[index],
                              style: const TextStyle(
                                fontSize: 10,
                                color: ThemeApplication.texte2,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (valeur, meta) {
                          if (valeur == meta.max) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            valeur.round().toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              color: ThemeApplication.texte2,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(12, (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: valeurs[index],
                          width: 14,
                          color: ThemeApplication.jaune,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
