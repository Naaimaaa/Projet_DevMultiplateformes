import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../socle/theme/theme_application.dart';

class GraphiqueTemperature extends StatelessWidget {
  final Map<int, double> temperatures;

  const GraphiqueTemperature({
    super.key,
    required this.temperatures,
  });

  @override
  Widget build(BuildContext context) {
    final List<int> annees = temperatures.keys.toList();
    annees.sort();

    final List<FlSpot> points = []; // FlSopt représente un point (x,y)

    for (int annee = annees.first; annee <= annees.last; annee++) {
      if (temperatures.containsKey(annee)) {
        // x correspond à l'année et y à la température
        points.add(FlSpot(annee.toDouble(), temperatures[annee]!),);
      } else {
        points.add(FlSpot.nullSpot);
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LineChart( // widget qui affiche le graphique
          LineChartData( // configuration du graphique
            lineBarsData: [
              LineChartBarData(
                spots: points,
                color: ThemeApplication.vert,
                barWidth: 2,
                isCurved: false,
                dotData: const FlDotData(show: true),
              ),
            ],
            titlesData: FlTitlesData( // graduations
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles( 
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 10,
                  reservedSize: 30,
                  maxIncluded: true,
                  getTitlesWidget: (valeur, meta) {
                    return Text(
                      valeur.toInt().toString(),
                      style: const TextStyle(fontSize: 10),
                    );
                  },
                ),
              ),
              leftTitles: const AxisTitles(
                axisNameWidget: Text('Température (°C)'),
                axisNameSize: 24,
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                ),
              ),
            ),
            gridData: const FlGridData(
              show: true,
              drawVerticalLine: false,
            ),
            lineTouchData: const LineTouchData(
              enabled: false,
            ),
          ),
        ),
      ),
    );
  }
}