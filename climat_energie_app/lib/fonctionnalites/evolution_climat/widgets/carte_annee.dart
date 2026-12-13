import 'package:flutter/material.dart';

import '../../../socle/theme/theme_application.dart';
import '../../../socle/modeles/donnees_nasa_power.dart';

class CarteAnnee extends StatefulWidget {
  final int annee;
  final double temperature;
  final List<ReleveMensuel> relevesMensuels;

  const CarteAnnee({
    super.key,
    required this.annee,
    required this.temperature,
    required this.relevesMensuels,
  });

  @override
  State<CarteAnnee> createState() => _CarteAnneeState();
}

class _CarteAnneeState extends State<CarteAnnee> {
  bool _survolee = false;

  final List<String> mois = const [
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

  // affiche les températures mensuelles
  void afficherDetails() {
    final releves = widget.relevesMensuels
        .where((r) => r.annee == widget.annee)
        .toList();

    releves.sort((a, b) => a.mois.compareTo(b.mois));

    // ouvre le pop up
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Année ${widget.annee}'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (releves.isEmpty) const Text('Aucun relevé mensuel disponible.'),

            for (final releve in releves)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(mois[releve.mois - 1]),
                  Text('${releve.temperatureC.toStringAsFixed(1)} °C'),
                ],
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // survol de la souris
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (event) {
        setState(() {
          _survolee = true;
        });
      },
      onExit: (event) {
        setState(() {
          _survolee = false;
        });
      },
      // animation du déplacement de la carte
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _survolee ? -3.0 : 0.0, 0),
        child: Card(
          // détécte le clic sur la carte
          child: InkWell(
            onTap: afficherDetails,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.annee.toString(),
                  style: const TextStyle(color: ThemeApplication.texte2),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.temperature.toStringAsFixed(1)} °C',
                  style: const TextStyle(
                    color: ThemeApplication.vert,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
