import 'package:flutter/material.dart';
import '../../theme/theme_application.dart';

class VueAucunLieu extends StatelessWidget {
  final void Function() choisirLieu; // fonction appelé quand l'utilisateur clique sur le bouton

  const VueAucunLieu({
    super.key,
    required this.choisirLieu,
  });

  @override
  Widget build(BuildContext context) {
    const IconData lieuIcon = Icons.location_on_outlined;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              lieuIcon,
              size: 48,
              color: ThemeApplication.vert,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun lieu sélectionné',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choisissez un lieu pour consulter les données.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: choisirLieu, // action à effectuer quand le bouton est cliqué
              child: const Text('Choisir un lieu'),
            ),
          ],
        ),
      ),
    );
  }
}