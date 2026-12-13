import 'package:flutter/material.dart';

import '../../../socle/modeles/lieu.dart';

/// Affiche un favori avec son état actif et son action de suppression.
class CarteFavoriItem extends StatelessWidget {
  const CarteFavoriItem({
    super.key,
    required this.lieu,
    required this.estActif,
    required this.onTap,
    required this.onSupprimer,
  });

  /// Lieu présenté dans la carte.
  final Lieu lieu;

  /// Met en évidence la carte si ce lieu est actuellement actif.
  final bool estActif;

  /// Active ce lieu.
  final VoidCallback onTap;

  /// Demande la confirmation de suppression de ce lieu.
  final VoidCallback? onSupprimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurPrincipale = theme.colorScheme.primary;
    final details = [
      if (lieu.sousTitre.isNotEmpty) lieu.sousTitre,
      lieu.coordonneesFormatees,
    ].join('\n');

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: estActif
              ? couleurPrincipale
              : theme.dividerColor.withValues(alpha: 0.35),
          width: estActif ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: estActif
              ? couleurPrincipale.withValues(alpha: 0.15)
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            Icons.location_on,
            color: estActif
                ? couleurPrincipale
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                lieu.nom,
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (estActif) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: couleurPrincipale.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Actif',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: couleurPrincipale,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(details),
        isThreeLine: lieu.sousTitre.isNotEmpty,
        trailing: IconButton(
          tooltip: 'Supprimer des favoris',
          icon: Icon(
            Icons.delete_outline,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          onPressed: onSupprimer,
        ),
      ),
    );
  }
}
