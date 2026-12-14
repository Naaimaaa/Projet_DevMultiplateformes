import 'package:climat_energie_app/fonctionnalites/production_solaire/ecrans/ecran_solaire.dart';
import 'package:climat_energie_app/fonctionnalites/recherche_lieu/ecrans/ecran_favoris.dart';
import 'package:climat_energie_app/fonctionnalites/recherche_lieu/ecrans/ecran_selection_lieu.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/ecrans/ecran_rentabilite.dart';
import 'package:flutter/material.dart';

import 'bandeau_lieu_actif.dart';
import 'menu_lateral.dart';

import '../../fonctionnalites/parametres/ecrans/ecran_parametres.dart';
import '../../fonctionnalites/evolution_climat/ecrans/ecran_climat.dart';
import '../../fonctionnalites/feux_foret/ecrans/ecran_feux.dart';

class SquelettePrincipal extends StatefulWidget {
  const SquelettePrincipal({super.key});

  @override
  State<SquelettePrincipal> createState() => _SquelettePrincipalState();
}

class _SquelettePrincipalState extends State<SquelettePrincipal> {
  int _indexSelectionne = 0; // indice de l'écran affiché

  // écrans provisoires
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

  // navigation provisoire vers les écrans
  void ouvrirPageProvisoire(String titre) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(titre),
          ),
          body: Center(
            child: Text(titre),
          ),
        ),
      ),
    );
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
        ouvrirAPropos: () {
          ouvrirPageProvisoire('À propos');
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
