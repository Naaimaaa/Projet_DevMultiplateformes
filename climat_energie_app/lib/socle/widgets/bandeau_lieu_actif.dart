import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/theme_application.dart';
import '../fournisseurs/fournisseur_lieu.dart';
import '../modeles/lieu.dart';

class BandeauLieuActif extends StatelessWidget {
  final void Function() changerLieu;

  const BandeauLieuActif({super.key, required this.changerLieu});

  @override
  Widget build(BuildContext context) {
    final FournisseurLieu fournisseur = context.watch<FournisseurLieu>();

    final Lieu lieu = fournisseur.lieuActuel;
    final bool estFavori = fournisseur.estLieuActuelFavori;

    const IconData icon = Icons.location_on_outlined;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(icon, color: ThemeApplication.vert, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Lieu sélectionné',
                    style: TextStyle(
                      color: ThemeApplication.texte2,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    lieu.libelleCourt,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () async {
                try {
                  await fournisseur.basculerFavori();
                } catch (_) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Impossible d’enregistrer les favoris. Réessayez.',
                      ),
                    ),
                  );
                }
              },
              icon: Icon(
                estFavori ? Icons.star : Icons.star_border,
                color: estFavori
                    ? ThemeApplication.jaune
                    : ThemeApplication.texte2,
              ),
            ),
            TextButton(onPressed: changerLieu, child: const Text('Modifier')),
          ],
        ),
      ),
    );
  }
}
