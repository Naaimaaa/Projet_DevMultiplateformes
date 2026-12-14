import 'package:flutter/material.dart';

import '../../../socle/modeles/lieu.dart';

/// Résume le lieu actif et permet de changer son statut de favori.
class CarteResumeLieu extends StatelessWidget {
  const CarteResumeLieu({
    super.key,
    required this.lieu,
    required this.estFavori,
    required this.onBasculerFavori,
  });

  /// Lieu actif dont le nom et les coordonnées sont affichés.
  final Lieu lieu;

  /// Détermine si l'icône indique un favori enregistré.
  final bool estFavori;

  /// Bascule le statut favori du lieu actif.
  final VoidCallback onBasculerFavori;

  @override
  Widget build(BuildContext context) {
    final couleurPrincipale = Theme.of(context).colorScheme.primary;
    final details = [
      if (lieu.sousTitre.isNotEmpty) lieu.sousTitre,
      lieu.coordonneesFormatees,
    ].join('\n');

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: couleurPrincipale.withValues(alpha: 0.14),
          child: Icon(Icons.location_on, color: couleurPrincipale),
        ),
        title: Text(
          lieu.nom,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(details),
        isThreeLine: lieu.sousTitre.isNotEmpty,
        trailing: IconButton(
          tooltip: estFavori ? 'Retirer des favoris' : 'Ajouter aux favoris',
          icon: Icon(
            estFavori ? Icons.star : Icons.star_border,
            color: estFavori ? Colors.amber : null,
          ),
          onPressed: onBasculerFavori,
        ),
      ),
    );
  }
}
