import 'package:flutter/material.dart';

/// Regroupe la recherche textuelle et l'accès à la position GPS.
class BarreRechercheLieu extends StatelessWidget {
  const BarreRechercheLieu({
    super.key,
    required this.controleur,
    required this.rechercheEnCours,
    required this.localisationEnCours,
    required this.enModeResultats,
    required this.onRechercher,
    required this.onEffacer,
    required this.onRequeteModifiee,
    required this.onUtiliserGps,
  });

  final TextEditingController controleur;
  final bool rechercheEnCours;
  final bool localisationEnCours;
  final bool enModeResultats;
  final VoidCallback onRechercher;
  final VoidCallback onEffacer;
  final ValueChanged<String> onRequeteModifiee;
  final VoidCallback onUtiliserGps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurPrincipale = theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controleur,
                textInputAction: TextInputAction.search,
                onChanged: onRequeteModifiee,
                onSubmitted: (_) => onRechercher(),
                decoration: InputDecoration(
                  hintText: 'Rechercher une ville, une adresse ou...',
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controleur,
                    builder: (context, valeur, _) {
                      if (valeur.text.isEmpty && !enModeResultats) {
                        return const SizedBox.shrink();
                      }
                      return IconButton(
                        tooltip: 'Effacer',
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: onEffacer,
                      );
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 48,
              height: 48,
              child: FilledButton(
                onPressed: rechercheEnCours ? null : onRechercher,
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: rechercheEnCours
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.search),
              ),
            ),
          ],
        ),
        if (!enModeResultats) ...[
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: localisationEnCours ? null : onUtiliserGps,
            style: FilledButton.styleFrom(
              backgroundColor: couleurPrincipale.withValues(alpha: 0.14),
              foregroundColor: couleurPrincipale,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.my_location, size: 18),
            label: const Text('Utiliser ma position actuelle'),
          ),
        ],
      ],
    );
  }
}
