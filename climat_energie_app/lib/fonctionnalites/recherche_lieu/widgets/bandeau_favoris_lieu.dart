import 'package:flutter/material.dart';

import '../../../socle/modeles/lieu.dart';

/// Présente les favoris comme des puces permettant de changer le lieu actif.
class BandeauFavorisLieu extends StatelessWidget {
  const BandeauFavorisLieu({
    super.key,
    required this.favoris,
    required this.lieuActuel,
    required this.onFavoriSelectionne,
  });

  /// Lieux disponibles pour une sélection rapide.
  final List<Lieu> favoris;

  /// Lieu dont la puce apparaît comme sélectionnée.
  final Lieu lieuActuel;

  /// Appelé après la sélection d'un favori.
  final ValueChanged<Lieu> onFavoriSelectionne;

  @override
  Widget build(BuildContext context) {
    final couleurPrincipale = Theme.of(context).colorScheme.primary;

    Widget creerPuce(Lieu favori) {
      final estActif = favori.cleCache == lieuActuel.cleCache;
      return ChoiceChip(
        selected: estActif,
        showCheckmark: false,
        avatar: Icon(
          Icons.star,
          size: 16,
          color: estActif ? couleurPrincipale : Colors.amber,
        ),
        label: Text(
          favori.nom,
          style: TextStyle(
            fontSize: 13,
            fontWeight: estActif ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) {
          FocusScope.of(context).unfocus();
          onFavoriSelectionne(favori);
        },
      );
    }

    // Une liste courte tient sur plusieurs lignes; une longue reste défilable.
    if (favoris.length <= 6) {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        children: favoris.map(creerPuce).toList(),
      );
    }

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: favoris.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) => creerPuce(favoris[index]),
      ),
    );
  }
}
