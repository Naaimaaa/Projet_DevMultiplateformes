import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../socle/fournisseurs/fournisseur_lieu.dart';
import '../../../socle/modeles/lieu.dart';
import '../widgets/bandeau_favoris_lieu.dart';
import '../widgets/barre_recherche_lieu.dart';
import '../widgets/carte_resume_lieu.dart';
import '../../../socle/widgets/carte_lieu.dart';
import '../widgets/liste_resultats_nominatim.dart';

class EcranSelectionLieu extends StatefulWidget {
  const EcranSelectionLieu({super.key, this.afficherBoutonRetour = true});

  final bool afficherBoutonRetour;

  @override
  State<EcranSelectionLieu> createState() => _EcranSelectionLieuState();
}

class _EcranSelectionLieuState extends State<EcranSelectionLieu> {
  final TextEditingController _controleurRecherche = TextEditingController();

  late Lieu _lieuBrouillon;
  int _versionDemandeSelection = 0;
  bool _localisationBrouillonEnCours = false;

  // Ces valeurs pilotent l'affichage des résultats et des retours de recherche.
  List<Lieu> _resultatsRecherche = [];
  String _derniereRequete = '';
  bool _rechercheEnCours = false;
  String? _messageErreur;

  @override
  void initState() {
    super.initState();
    _lieuBrouillon = context.read<FournisseurLieu>().lieuActuel;
  }

  @override
  void dispose() {
    _controleurRecherche.dispose();
    super.dispose();
  }

  Future<void> _lancerRecherche() async {
    final requete = _controleurRecherche.text.trim();
    final versionDemande = ++_versionDemandeSelection;
    // Évite d'envoyer à Nominatim des requêtes trop courtes ou vides.
    if (requete.length < 2) {
      setState(() {
        _messageErreur = 'Saisissez au moins 2 caractères pour rechercher.';
        _resultatsRecherche = [];
        _rechercheEnCours = false;
        _localisationBrouillonEnCours = false;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _rechercheEnCours = true;
      _localisationBrouillonEnCours = false;
      _messageErreur = null;
      _derniereRequete = requete;
      _resultatsRecherche = [];
    });

    try {
      final resultats = await context.read<FournisseurLieu>().rechercherLieux(
        requete,
      );
      if (!mounted || versionDemande != _versionDemandeSelection) return;

      setState(() {
        _rechercheEnCours = false;
        _resultatsRecherche = resultats;
        if (resultats.isEmpty) {
          _messageErreur = 'Aucun lieu trouvé pour « $requete ».';
        }
      });
    } catch (e) {
      if (!mounted || versionDemande != _versionDemandeSelection) return;
      setState(() {
        _rechercheEnCours = false;
        _messageErreur = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _modifierRequete(String _) {
    _versionDemandeSelection++;
    setState(() {
      _resultatsRecherche = [];
      _derniereRequete = '';
      _rechercheEnCours = false;
      _localisationBrouillonEnCours = false;
      _messageErreur = null;
    });
  }

  void _effacerRecherche() {
    _versionDemandeSelection++;
    _controleurRecherche.clear();
    setState(() {
      _resultatsRecherche = [];
      _derniereRequete = '';
      _rechercheEnCours = false;
      _localisationBrouillonEnCours = false;
      _messageErreur = null;
    });
  }

  void _selectionnerBrouillon(Lieu lieu) {
    _versionDemandeSelection++;
    setState(() {
      _lieuBrouillon = lieu;
      _rechercheEnCours = false;
      _localisationBrouillonEnCours = false;
      _messageErreur = null;
    });
  }

  Future<void> _utiliserGps() async {
    FocusScope.of(context).unfocus();
    // Les résultats précédents ne doivent pas rester visibles après le changement de mode.
    _effacerRecherche();

    final fournisseur = context.read<FournisseurLieu>();
    final versionDemande = ++_versionDemandeSelection;
    setState(() {
      _localisationBrouillonEnCours = true;
      _messageErreur = null;
    });

    try {
      final lieu = await fournisseur.determinerLieuDepuisPositionActuelle();
      if (!mounted || versionDemande != _versionDemandeSelection) return;
      setState(() {
        _lieuBrouillon = lieu;
        _localisationBrouillonEnCours = false;
      });
    } catch (e) {
      if (!mounted || versionDemande != _versionDemandeSelection) return;
      setState(() => _localisationBrouillonEnCours = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _choisirParCoordonnees(double latitude, double longitude) async {
    _effacerRecherche();
    final versionDemande = ++_versionDemandeSelection;
    setState(() {
      _localisationBrouillonEnCours = true;
      _messageErreur = null;
    });

    try {
      final lieu = await context
          .read<FournisseurLieu>()
          .determinerLieuParCoordonnees(latitude, longitude);
      if (!mounted || versionDemande != _versionDemandeSelection) return;
      setState(() {
        _lieuBrouillon = lieu;
        _localisationBrouillonEnCours = false;
      });
    } catch (e) {
      if (!mounted || versionDemande != _versionDemandeSelection) return;
      setState(() {
        _localisationBrouillonEnCours = false;
        _messageErreur = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _confirmerLieu() {
    context.read<FournisseurLieu>().selectionnerLieu(_lieuBrouillon);
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _basculerFavori(Lieu lieu) async {
    try {
      await context.read<FournisseurLieu>().basculerFavori(lieu);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’enregistrer les favoris. Réessayez.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fournisseurLieu = context.watch<FournisseurLieu>();
    final favoris = fournisseurLieu.favoris;
    final estBrouillonFavori = favoris.any(
      (favori) => favori.cleCache == _lieuBrouillon.cleCache,
    );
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
                localisationEnCours:
                    _localisationBrouillonEnCours ||
                    fournisseurLieu.localisationEnCours,
                enModeResultats: enModeResultats,
                onRechercher: _lancerRecherche,
                onEffacer: _effacerRecherche,
                onRequeteModifiee: _modifierRequete,
                onUtiliserGps: _utiliserGps,
              ),
              if (!enModeResultats && favoris.isNotEmpty) ...[
                const SizedBox(height: 8),
                BandeauFavorisLieu(
                  favoris: favoris,
                  lieuActuel: _lieuBrouillon,
                  onFavoriSelectionne: _selectionnerBrouillon,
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
                  lieuActuel: _lieuBrouillon,
                  favoris: favoris,
                  onLieuSelectionne: _selectionnerBrouillon,
                  onBasculerFavori: _basculerFavori,
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: CarteSelectionLieu(
                  lieuSelectionne: _lieuBrouillon,
                  chargementEnCours:
                      _localisationBrouillonEnCours ||
                      fournisseurLieu.localisationEnCours,
                  afficherAide: !enModeResultats,
                  onPositionSelectionnee: (lat, lon) {
                    _choisirParCoordonnees(lat, lon);
                  },
                ),
              ),
              if (!enModeResultats) ...[
                const SizedBox(height: 12),
                CarteResumeLieu(
                  lieu: _lieuBrouillon,
                  estFavori: estBrouillonFavori,
                  onBasculerFavori: () => _basculerFavori(_lieuBrouillon),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _localisationBrouillonEnCours
                    ? null
                    : _confirmerLieu,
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
