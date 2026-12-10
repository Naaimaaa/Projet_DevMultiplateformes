import 'package:flutter/material.dart';
import '../../theme/theme_application.dart';

class VueAucunResultat extends StatelessWidget {
  final String message;
  final void Function() reessayer; // fonction appelé quand l'utilisateur clique sur le bouton


  const VueAucunResultat({
    super.key,
    this.message = 'Aucun résultat trouvé.',
    required this.reessayer,
  });

  @override
  Widget build(BuildContext context) {
    const IconData rechercheIcon = Icons.search_off;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              rechercheIcon,
              size: 48,
              color: ThemeApplication.texte2,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: reessayer, // action à effectuer quand le bouton est cliqué
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}