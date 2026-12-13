import 'package:flutter/material.dart';

import '../../../socle/modeles/donnees_nasa_power.dart';
import 'carte_annee.dart';

class GrilleCartesAnnees extends StatelessWidget {
  final Map<int, double> temperatures;
  final List<ReleveMensuel> relevesMensuels;

  const GrilleCartesAnnees({
    super.key,
    required this.temperatures,
    required this.relevesMensuels,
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
      itemBuilder: (context, index) {
        // fonction appelé à chaque construction de cartes
        final int annee = annees[index];
        return CarteAnnee(
          annee: annee,
          temperature: temperatures[annee]!,
          relevesMensuels: relevesMensuels,
        );
      },
    );
  }
}
