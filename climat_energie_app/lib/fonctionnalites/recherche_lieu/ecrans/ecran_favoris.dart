import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../socle/fournisseurs/fournisseur_lieu.dart';
import '../../../socle/modeles/lieu.dart';
import '../widgets/carte_confirmation_suppression.dart';
import '../widgets/carte_favori_item.dart';
import 'ecran_selection_lieu.dart';

class EcranFavoris extends StatefulWidget {
  const EcranFavoris({super.key});

  @override
  State<EcranFavoris> createState() => _EcranFavorisState();
}

class _EcranFavorisState extends State<EcranFavoris> {
  // Le lieu reste mémorisé ici pendant que l'utilisateur confirme sa suppression.
  Lieu? _lieuASupprimer;
  bool _suppressionEnCours = false;

  @override
  Widget build(BuildContext context) {
    final fournisseurLieu = context.watch<FournisseurLieu>();
    final favoris = fournisseurLieu.favoris;
    final lieuActuel = fournisseurLieu.lieuActuel;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes favoris'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              label: Text(
                '${favoris.length} lieu${favoris.length > 1 ? 'x' : ''}',
                style: theme.textTheme.labelMedium,
              ),
              side: BorderSide.none,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Sélectionnez un lieu favori pour l\'appliquer aux quatre onglets. '
              'Vos favoris sont conservés localement.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (favoris.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'Aucun lieu favori enregistré.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ...favoris.map((lieu) {
                final estActif = lieu.cleCache == lieuActuel.cleCache;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CarteFavoriItem(
                    lieu: lieu,
                    estActif: estActif,
                    onTap: () => fournisseurLieu.selectionnerLieu(lieu),
                    onSupprimer: _suppressionEnCours
                        ? null
                        : () => setState(() => _lieuASupprimer = lieu),
                  ),
                );
              }),
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EcranSelectionLieu()),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text(
                'Ajouter un lieu',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (_lieuASupprimer != null) ...[
              const SizedBox(height: 16),
              CarteConfirmationSuppression(
                lieu: _lieuASupprimer!,
                suppressionEnCours: _suppressionEnCours,
                onAnnuler: () => setState(() => _lieuASupprimer = null),
                onConfirmer: () async {
                  if (_suppressionEnCours) return;
                  final cible = _lieuASupprimer!;
                  final messager = ScaffoldMessenger.of(context);
                  setState(() => _suppressionEnCours = true);
                  try {
                    await fournisseurLieu.basculerFavori(cible);
                    if (!mounted || _lieuASupprimer != cible) return;
                    setState(() => _lieuASupprimer = null);
                  } catch (_) {
                    if (!mounted) return;
                    messager.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Impossible d’enregistrer les favoris. Réessayez.',
                        ),
                      ),
                    );
                  } finally {
                    if (mounted) {
                      setState(() => _suppressionEnCours = false);
                    }
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
