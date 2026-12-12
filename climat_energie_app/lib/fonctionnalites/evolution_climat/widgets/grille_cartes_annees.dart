import 'package:flutter/material.dart';

import '../../../socle/theme/theme_application.dart';

class GrilleCartesAnnees extends StatelessWidget {
  final Map<int, double> temperatures;

  const GrilleCartesAnnees({
    super.key,
    required this.temperatures,
  });

  @override
  Widget build(BuildContext context) {
    final List<int> annees = temperatures.keys.toList();
    annees.sort();

    return GridView.builder(
      // dimension de la grille responsive
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisExtent: 100,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: annees.length, // nombre de cartes
      itemBuilder: (context, index) {  // fonction appelé à chaque construction de cartes
        final int annee = annees[index];
        final double temperature = temperatures[annee]!;

        return Card( // contenue de chaque cartes
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                annee.toString(),
                style: const TextStyle(
                  color: ThemeApplication.texte2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${temperature.toStringAsFixed(1)} °C', // convertion en string avec un seul chiffre après la virgule
                style: const TextStyle(
                  color: ThemeApplication.vert,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}