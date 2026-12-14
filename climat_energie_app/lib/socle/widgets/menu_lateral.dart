import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/theme_application.dart';
import '../fournisseurs/fournisseur_lieu.dart';

class MenuLateral extends StatelessWidget {
  // fonctions appelé quand l'utilisateur appuie sur les boutons
  final void Function() changerLieu;
  final void Function() ouvrirFavoris;
  final void Function() ouvrirParametres;

  const MenuLateral({
    super.key,
    required this.changerLieu,
    required this.ouvrirFavoris,
    required this.ouvrirParametres,
  });

  @override
  Widget build(BuildContext context) {
    final FournisseurLieu fournisseur = context.watch<FournisseurLieu>();
    
    const IconData soleilIcon = Icons.wb_sunny_outlined;
    const IconData lieuActuelIcon = Icons.location_on_outlined;
    const IconData changerLieuIcon = Icons.location_searching;    
    const IconData lieuxFavorisIcon = Icons.star_border;    
    const IconData parametreIcon = Icons.settings_outlined;    

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              color: ThemeApplication.vert,
            ),
            child: Row(
              children: [
                Icon(
                  soleilIcon,
                  color: Colors.white,
                  size: 40,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ClimatEnergieApp',
                    style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(
              lieuActuelIcon,
              color: ThemeApplication.vert,
            ),
            title: const Text('Lieu actuel'),
            subtitle: Text(fournisseur.lieuActuel.libelleCourt),
          ),

          const Divider(),

          ListTile(
            leading: const Icon(
              changerLieuIcon,
              color: ThemeApplication.vert,
            ),
            title: const Text('Changer de lieu'),
            onTap: () {
              Navigator.pop(context);
              changerLieu();
            },
          ),

          ListTile(
            leading: const Icon(
              lieuxFavorisIcon,
              color: ThemeApplication.vert,
            ),
            title: const Text('Lieux favoris'),
            onTap: () {
              Navigator.pop(context);
              ouvrirFavoris();
            },
          ),

          ListTile(
            leading: const Icon(
              parametreIcon,
              color: ThemeApplication.vert,
            ),
            title: const Text('Paramètres'),
            onTap: () {
              Navigator.pop(context);
              ouvrirParametres();
            },
          ),
        ],
      ),
    );
  }
}