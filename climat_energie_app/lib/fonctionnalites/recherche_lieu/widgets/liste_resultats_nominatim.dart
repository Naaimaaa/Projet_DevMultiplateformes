import 'package:flutter/material.dart';

import '../../../socle/modeles/lieu.dart';

/// Affiche les résultats Nominatim et leurs actions de sélection et de favori.
class ListeResultatsNominatim extends StatelessWidget {
  const ListeResultatsNominatim({
    super.key,
    required this.resultats,
    required this.requete,
    required this.lieuActuel,
    required this.favoris,
    required this.onLieuSelectionne,
    required this.onBasculerFavori,
  });

  /// Lieux renvoyés pour la recherche courante.
  final List<Lieu> resultats;

  /// Texte associé aux résultats affichés.
  final String requete;

  /// Sert à mettre en évidence le lieu actif.
  final Lieu lieuActuel;

  /// Sert à marquer les résultats déjà enregistrés comme favoris.
  final List<Lieu> favoris;

  /// Active le résultat choisi.
  final ValueChanged<Lieu> onLieuSelectionne;

  /// Ajoute ou retire le résultat choisi des favoris.
  final ValueChanged<Lieu> onBasculerFavori;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurPrincipale = theme.colorScheme.primary;
    final nb = resultats.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$nb résultat${nb > 1 ? 's' : ''} pour « $requete »',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text('Nominatim', style: theme.textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 6),
        // Limite la hauteur pour laisser de la place à la carte sous la liste.
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 250),
          child: ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            itemCount: nb,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final lieu = resultats[index];
              final estSelectionne = lieu == lieuActuel;
              // La clé normalisée identifie le favori même si son libellé diffère.
              final estFavori = favoris.any((f) => f.cleCache == lieu.cleCache);
              final details = [
                if (lieu.sousTitre.isNotEmpty) lieu.sousTitre,
                lieu.coordonneesFormatees,
              ].join('\n');

              return Material(
                color: estSelectionne
                    ? couleurPrincipale.withValues(alpha: 0.12)
                    : theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: estSelectionne
                        ? couleurPrincipale
                        : theme.dividerColor.withValues(alpha: 0.35),
                    width: estSelectionne ? 1.5 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () => onLieuSelectionne(lieu),
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: estSelectionne ? couleurPrincipale : null,
                  ),
                  title: Text(
                    lieu.nom,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(details),
                  isThreeLine: lieu.sousTitre.isNotEmpty,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: estFavori
                            ? 'Retirer des favoris'
                            : 'Ajouter aux favoris',
                        icon: Icon(
                          estFavori ? Icons.star : Icons.star_border,
                          color: estFavori ? Colors.amber : null,
                        ),
                        onPressed: () => onBasculerFavori(lieu),
                      ),
                      Icon(
                        estSelectionne
                            ? Icons.check_circle_outline
                            : Icons.chevron_right,
                        color: estSelectionne ? couleurPrincipale : null,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
