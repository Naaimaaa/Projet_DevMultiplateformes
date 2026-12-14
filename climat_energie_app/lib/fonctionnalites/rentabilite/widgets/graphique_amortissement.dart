import 'dart:math' as math;

import 'package:climat_energie_app/fonctionnalites/rentabilite/domaine/calculateur_rentabilite.dart';
import 'package:climat_energie_app/socle/theme/theme_application.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class GraphiqueAmortissement extends StatelessWidget {
  const GraphiqueAmortissement({
    super.key,
    required this.projection,
    required this.coutInstallationEur,
    required this.horizonAnnees,
  });

  final List<PointProjectionAnnuelle> projection;
  final double coutInstallationEur;
  final int horizonAnnees;

  String _formaterEuros(double valeur) {
    final arrondi = valeur.round().toString();
    return '${arrondi.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]} ')} €';
  }

  @override
  Widget build(BuildContext context) {
    final pointsGains = projection
        .map((p) => FlSpot(p.annee.toDouble(), p.gainsCumulesEur))
        .toList();

    final maxGains = projection.fold(
      0.0,
      (acc, p) => math.max(acc, p.gainsCumulesEur),
    );
    final plafondY = math.max(
      1000.0,
      math.max(maxGains, coutInstallationEur) * 1.15,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                'Projection des gains cumulés sur $horizonAnnees ans',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: ThemeApplication.texte,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  const _ElementLegende(
                    couleur: ThemeApplication.vert,
                    libelle: 'Gains cumulés',
                  ),
                  _ElementLegende(
                    couleur: ThemeApplication.orange,
                    libelle:
                        'Coût initial (${_formaterEuros(coutInstallationEur)})',
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 230,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: horizonAnnees.toDouble(),
                  minY: 0,
                  maxY: plafondY,
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => ThemeApplication.texte,
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final annee = spot.x.toInt();
                          final bilan = spot.y - coutInstallationEur;
                          final signe = bilan >= 0 ? '+' : '';
                          return LineTooltipItem(
                            'Année $annee\n'
                            'Cumulé : ${_formaterEuros(spot.y)}\n'
                            'Bilan : $signe${_formaterEuros(bilan)}',
                            const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: coutInstallationEur,
                        color: ThemeApplication.orange,
                        strokeWidth: 2,
                        dashArray: [6, 4],
                      ),
                    ],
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
                        interval: horizonAnnees <= 15 ? 3 : 5,
                        reservedSize: 28,
                        getTitlesWidget: (valeur, meta) {
                          final annee = valeur.toInt();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${annee}a',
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
                        reservedSize: 48,
                        getTitlesWidget: (valeur, meta) {
                          if (valeur == meta.max) {
                            return const SizedBox.shrink();
                          }
                          final milliers = valeur / 1000.0;
                          final texte = milliers >= 1
                              ? '${milliers.toStringAsFixed(milliers % 1 == 0 ? 0 : 1)}k€'
                              : '${valeur.round()}€';
                          return Text(
                            texte,
                            style: const TextStyle(
                              fontSize: 10,
                              color: ThemeApplication.texte2,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: pointsGains,
                      isCurved: false,
                      color: ThemeApplication.vert,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: ThemeApplication.vert.withValues(alpha: 0.14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ElementLegende extends StatelessWidget {
  const _ElementLegende({
    required this.couleur,
    required this.libelle,
  });

  final Color couleur;
  final String libelle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 3,
          color: couleur,
        ),
        const SizedBox(width: 6),
        Text(
          libelle,
          style: const TextStyle(
            fontSize: 11,
            color: ThemeApplication.texte2,
          ),
        ),
      ],
    );
  }
}
