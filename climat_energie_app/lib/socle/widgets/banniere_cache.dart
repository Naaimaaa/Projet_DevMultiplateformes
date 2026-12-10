import 'package:flutter/material.dart';
import '../theme/theme_application.dart';

class BanniereCache {
  static void afficher(BuildContext context) {
    const IconData icon = Icons.check_circle_outline ;

    const SnackBar barre = SnackBar(
      duration: Duration(seconds: 2),
      backgroundColor: ThemeApplication.vert,
      behavior: SnackBarBehavior.floating,
      content: Row(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Données récupérées depuis le cache',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    // récupération du gestionnaire de l'affichage
    ScaffoldMessengerState gestionnaire = ScaffoldMessenger.of(context);

    // affichage
    gestionnaire.showSnackBar(barre);
  }
}