import 'package:climat_energie_app/fonctionnalites/production_solaire/ecrans/ecran_solaire.dart';
import 'package:climat_energie_app/fonctionnalites/recherche_lieu/ecrans/ecran_favoris.dart';
import 'package:climat_energie_app/fonctionnalites/recherche_lieu/ecrans/ecran_selection_lieu.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/ecrans/ecran_rentabilite.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'bandeau_lieu_actif.dart';
import 'menu_lateral.dart';
import 'banniere_cache.dart';

import '../../fonctionnalites/parametres/ecrans/ecran_parametres.dart';
import '../../fonctionnalites/evolution_climat/ecrans/ecran_climat.dart';
import '../../fonctionnalites/feux_foret/ecrans/ecran_feux.dart';

import '../fournisseurs/fournisseur_climat_solaire.dart';

class SquelettePrincipal extends StatefulWidget {
  const SquelettePrincipal({super.key});

  @override
  State<SquelettePrincipal> createState() => _SquelettePrincipalState();
}

class _SquelettePrincipalState extends State<SquelettePrincipal> {
  int _indexSelectionne = 0; // indice de l'écran affiché
  late final FournisseurClimatSolaire _fournisseurClimatSolaire;
  bool _notificationCacheAffichee = false;

  final List<Widget> _ecrans = const [
    EcranClimat(),
    EcranSolaire(),
    EcranRentabilite(),
    EcranFeux(),
  ];

  // modifie l'indice de l'écran sélectionné et actualise l'interface
  void changerEcran(int index) {
    setState(() {
      _indexSelectionne = index;
    });
  }

  // Ouvre l'écran de sélection depuis le bandeau ou le menu latéral.
  void _ouvrirSelectionLieu() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EcranSelectionLieu()),
    );
  }

  // Ouvre la liste des lieux enregistrés comme favoris.
  void _ouvrirFavoris() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EcranFavoris()),
    );
  }

  /// affiche une notification si les données sont récupérées depuis le cache
  void verifierCache() {
    if (_fournisseurClimatSolaire.chargementEnCours) {
      _notificationCacheAffichee = false;
      return;
    }

    if (_fournisseurClimatSolaire.depuisCache && _fournisseurClimatSolaire.erreur == null && _fournisseurClimatSolaire.donnees != null && !_notificationCacheAffichee) {
      _notificationCacheAffichee = true;

      WidgetsBinding.instance.addPostFrameCallback((_) { // attends que l'interface soit construit avant d'afficher la notification
        if (mounted) {
          BanniereCache.afficher(context);
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fournisseurClimatSolaire = context.read<FournisseurClimatSolaire>();
    _fournisseurClimatSolaire.addListener(verifierCache); // fonction executé à chaque fois que le fournisseur appelle notifyListeners
    verifierCache();
  }

  @override
  void dispose() {
    _fournisseurClimatSolaire.removeListener(verifierCache);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    const IconData climatIcon = Icons.thermostat;
    const IconData solaireIcon = Icons.wb_sunny_outlined;
    const IconData rentabiliteIcon = Icons.bar_chart;
    const IconData feuxIcon = Icons.local_fire_department_outlined;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ClimatEnergieApp'),
      ),

      drawer: MenuLateral(
        changerLieu: _ouvrirSelectionLieu,
        ouvrirFavoris: _ouvrirFavoris,
        ouvrirParametres: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EcranParametres(),
            ),
          );
        },
      ),

      body: Column(
        children: [
          BandeauLieuActif(changerLieu: _ouvrirSelectionLieu),
          Expanded(
            child: IndexedStack( // affiche l'écran de l'index fourni et conserve l'état des autres
              index: _indexSelectionne,
              children: _ecrans,
            ),
          ),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexSelectionne,
        onDestinationSelected: changerEcran,
        destinations: const [
          NavigationDestination(
            icon: Icon(climatIcon),
            label: 'Climat',
          ),
          NavigationDestination(
            icon: Icon(solaireIcon),
            label: 'Solaire',
          ),
          NavigationDestination(
            icon: Icon(rentabiliteIcon),
            label: 'Rentabilité',
          ),
          NavigationDestination(
            icon: Icon(feuxIcon),
            label: 'Feux',
          ),
        ],
      ),
    );
  }
}
