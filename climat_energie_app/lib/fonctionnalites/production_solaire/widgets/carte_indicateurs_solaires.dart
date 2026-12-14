import 'package:flutter/material.dart';

import '../../../socle/theme/theme_application.dart';
import '../domaine/calculateur_solaire.dart';

class CarteIndicateursSolaires extends StatelessWidget {
  const CarteIndicateursSolaires({
    super.key,
    required this.resultat,
  });

  final ResultatProductionSolaire resultat;

  String _formaterEntier(double valeur) {
    final arrondi = valeur.round().toString();
    return arrondi.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]} ',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Production électrique annuelle estimée',
              style: TextStyle(
                fontSize: 13,
                color: ThemeApplication.texte2,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${_formaterEntier(resultat.productionAnnuelleKwh)} kWh',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: ThemeApplication.vert,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  '/ an',
                  style: TextStyle(
                    fontSize: 14,
                    color: ThemeApplication.texte2,
                  ),
                ),
              ],
            ),
            const Divider(height: 20, color: ThemeApplication.bordure),
            Row(
              children: [
                Expanded(
                  child: _SousIndicateur(
                    icone: Icons.wb_sunny_outlined,
                    couleurIcone: ThemeApplication.jaune,
                    libelle: 'Irradiance moyenne',
                    valeur:
                        '${resultat.irradianceMoyenneAnnuelleKwhM2Jour.toStringAsFixed(2)} kWh/m²/j',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SousIndicateur(
                    icone: Icons.bolt_outlined,
                    couleurIcone: ThemeApplication.vert,
                    libelle: 'Productible',
                    valeur:
                        '${_formaterEntier(resultat.productibleSpecifiqueKwhParKwc)} kWh/kWc',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SousIndicateur extends StatelessWidget {
  const _SousIndicateur({
    required this.icone,
    required this.couleurIcone,
    required this.libelle,
    required this.valeur,
  });

  final IconData icone;
  final Color couleurIcone;
  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, size: 20, color: couleurIcone),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                libelle,
                style: const TextStyle(
                  fontSize: 11,
                  color: ThemeApplication.texte2,
                ),
              ),
              Text(
                valeur,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ThemeApplication.texte,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
