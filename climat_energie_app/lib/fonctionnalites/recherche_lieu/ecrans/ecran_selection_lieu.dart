import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../socle/fournisseurs/fournisseur_lieu.dart';
import '../../../socle/modeles/lieu.dart';
import '../widgets/bandeau_favoris_lieu.dart';
import '../widgets/barre_recherche_lieu.dart';
import '../widgets/carte_resume_lieu.dart';
import '../widgets/carte_selection_lieu.dart';
import '../widgets/liste_resultats_nominatim.dart';

class EcranSelectionLieu extends StatefulWidget {
  const EcranSelectionLieu({super.key, this.afficherBoutonRetour = true});

  final bool afficherBoutonRetour;

  @override
  State<EcranSelectionLieu> createState() => _EcranSelectionLieuState();
}

class _EcranSelectionLieuState extends State<EcranSelectionLieu> {
  final TextEditingController _controleurRecherche = TextEditingController();

  // Ces valeurs pilotent l'affichage des résultats et des retours de recherche.
  List<Lieu> _resultatsRecherche = [];
  String _derniereRequete = '';
  bool _rechercheEnCours = false;
  String? _messageErreur;

  @override
  void dispose() {
    _controleurRecherche.dispose();
    super.dispose();
  }

  Future<void> _lancerRecherche() async {
    final requete = _controleurRecherche.text.trim();
    // Évite d'envoyer à Nominatim des requêtes trop courtes ou vides.
    if (requete.length < 2) {
      setState(() {
        _messageErreur = 'Saisissez au moins 2 caractères pour rechercher.';
        _resultatsRecherche = [];
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _rechercheEnCours = true;
      _messageErreur = null;
      _derniereRequete = requete;
    });

    try {
      final resultats = await context.read<FournisseurLieu>().rechercherLieux(
        requete,
      );
      if (!mounted) return;

      setState(() {
        _rechercheEnCours = false;
        _resultatsRecherche = resultats;
        if (resultats.isEmpty) {
          _messageErreur = 'Aucun lieu trouvé pour « $requete ».';
        } else {
          // Sélectionne le premier résultat pour synchroniser la carte.
          context.read<FournisseurLieu>().selectionnerLieu(resultats.first);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _rechercheEnCours = false;
        _messageErreur = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _effacerRecherche() {
    _controleurRecherche.clear();
    setState(() {
      _resultatsRecherche = [];
      _derniereRequete = '';
      _messageErreur = null;
    });
  }

  Future<void> _utiliserGps() async {
    FocusScope.of(context).unfocus();
    // Les résultats précédents ne doivent pas rester visibles après le changement de mode.
    _effacerRecherche();

    final fournisseur = context.read<FournisseurLieu>();
    final succes = await fournisseur.utiliserPositionActuelle();

    // La page peut avoir été fermée pendant la demande de localisation.
    if (!mounted) return;
    if (!succes && fournisseur.erreurLocalisation != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(fournisseur.erreurLocalisation!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fournisseurLieu = context.watch<FournisseurLieu>();
    final lieuActuel = fournisseurLieu.lieuActuel;
    final favoris = fournisseurLieu.favoris;
    final enModeResultats = _resultatsRecherche.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.afficherBoutonRetour,
        title: Text(
          enModeResultats ? 'Choisissez un lieu' : 'ClimatEnergieApp',
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BarreRechercheLieu(
                controleur: _controleurRecherche,
                rechercheEnCours: _rechercheEnCours,
                localisationEnCours: fournisseurLieu.localisationEnCours,
                enModeResultats: enModeResultats,
                onRechercher: _lancerRecherche,
                onEffacer: _effacerRecherche,
                onUtiliserGps: _utiliserGps,
              ),
              if (!enModeResultats && favoris.isNotEmpty) ...[
                const SizedBox(height: 8),
                BandeauFavorisLieu(
                  favoris: favoris,
                  lieuActuel: lieuActuel,
                  onFavoriSelectionne: fournisseurLieu.selectionnerLieu,
                ),
              ],
              if (_messageErreur != null) ...[
                const SizedBox(height: 8),
                Text(
                  _messageErreur!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (enModeResultats) ...[
                const SizedBox(height: 12),
                ListeResultatsNominatim(
                  resultats: _resultatsRecherche,
                  requete: _derniereRequete,
                  lieuActuel: lieuActuel,
                  favoris: favoris,
                  onLieuSelectionne: fournisseurLieu.selectionnerLieu,
                  onBasculerFavori: fournisseurLieu.basculerFavori,
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: CarteSelectionLieu(
                  lieuSelectionne: lieuActuel,
                  chargementEnCours: fournisseurLieu.localisationEnCours,
                  afficherAide: !enModeResultats,
                  onPositionSelectionnee: (lat, lon) {
                    _effacerRecherche();
                    fournisseurLieu.selectionnerParCoordonnees(lat, lon);
                  },
                ),
              ),
              if (!enModeResultats) ...[
                const SizedBox(height: 12),
                CarteResumeLieu(
                  lieu: lieuActuel,
                  estFavori: fournisseurLieu.estLieuActuelFavori,
                  onBasculerFavori: () => fournisseurLieu.basculerFavori(),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Confirmer le lieu'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
