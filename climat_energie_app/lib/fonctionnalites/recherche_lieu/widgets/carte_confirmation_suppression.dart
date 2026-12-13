import 'package:flutter/material.dart';

import '../../../socle/modeles/lieu.dart';

/// Affiche la demande de confirmation avant de retirer un favori.
class CarteConfirmationSuppression extends StatelessWidget {
  const CarteConfirmationSuppression({
    super.key,
    required this.lieu,
    required this.onAnnuler,
    required this.onConfirmer,
    this.suppressionEnCours = false,
  });

  /// Favori concerné par la confirmation.
  final Lieu lieu;

  /// Ferme la confirmation sans modifier les favoris.
  final VoidCallback onAnnuler;

  /// Confirme le retrait du favori.
  final VoidCallback onConfirmer;

  /// Indique si la suppression est en cours.
  final bool suppressionEnCours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurErreur = theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: couleurErreur.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.delete_outline, color: couleurErreur, size: 20),
              const SizedBox(width: 8),
              Text(
                'Supprimer ce favori ?',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Voulez-vous vraiment retirer « ${lieu.libelleCourt} » '
            'de votre liste de lieux favoris ?',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: suppressionEnCours ? null : onAnnuler,
                child: const Text('Annuler'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: suppressionEnCours ? null : onConfirmer,
                style: FilledButton.styleFrom(backgroundColor: couleurErreur),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
