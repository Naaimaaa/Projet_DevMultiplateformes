import 'package:flutter/material.dart';
import '../../theme/theme_application.dart';

class VueErreur extends StatelessWidget {
  final String message;
  final void Function() reessayer; // fonction appelé quand l'utilisateur clique sur le bouton

  const VueErreur({
    super.key,
    required this.message,
    required this.reessayer,
  });

  @override
  Widget build(BuildContext context) {
    const IconData erreurIcon = Icons.error_outline;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              erreurIcon,
              size: 48,
              color: ThemeApplication.orange,
            ),
            const SizedBox(height: 16),
            const Text(
              'Une erreur est survenue',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: reessayer,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}