import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../socle/modeles/donnees_nasa_power.dart';
import '../../../socle/fournisseurs/fournisseur_climat_solaire.dart';
import '../../../socle/theme/theme_application.dart';

import '../../../socle/widgets/vues_etat/vue_chargement.dart';
import '../../../socle/widgets/vues_etat/vue_erreur.dart';
import '../../../socle/widgets/vues_etat/vue_aucun_resultat.dart';

import '../domaine/calculateur_climat.dart';
import '../widgets/grille_cartes_annees.dart';
import '../widgets/graphique_temperature.dart';

class EcranClimat extends StatefulWidget {
  const EcranClimat({super.key});

  @override
  State<EcranClimat> createState() => _EcranClimatState();
}

class _EcranClimatState extends State<EcranClimat> {
  bool _afficherGraphique = false;

  // change le mode d'affichage
  void changerAffichage(bool graphique) {
    setState(() {
      _afficherGraphique = graphique;
    });
  }

  @override
  Widget build(BuildContext context) {
    final FournisseurClimatSolaire fournisseur = context
        .watch<FournisseurClimatSolaire>();

    // gestion du chargement
    if (fournisseur.chargementEnCours) {
      return const VueChargement();
    }

    // gestion des erreurs
    if (fournisseur.erreur != null) {
      return VueErreur(
        message: fournisseur.erreur!,
        reessayer: () {
          final lieu = fournisseur.lieuCharge;

          if (lieu != null) {
            fournisseur.chargerPourLieu(lieu, forcerRafraichissement: true);
          }
        },
      );
    }

    // récupération des données
    final DonneesNasaPower? donnees = fournisseur.donnees;

    if (donnees == null || donnees.temperaturesAnnuelles.isEmpty) {
      return VueAucunResultat(
        message: 'Aucune température disponible.',
        reessayer: () {
          final lieu = fournisseur.lieuCharge;

          if (lieu != null) {
            fournisseur.chargerPourLieu(lieu, forcerRafraichissement: true);
          }
        },
      );
    }

    // calcul des moyennes
    final int debut = donnees.anneeDebut;
    final int fin = donnees.anneeFin;

    // dix années du début
    final double? moyenneDebut = CalculateurClimat.calculerMoyenne(
      donnees.temperaturesAnnuelles,
      debut,
      debut + 9,
    );

    // dix années de la fin
    final double? moyenneFin = CalculateurClimat.calculerMoyenne(
      donnees.temperaturesAnnuelles,
      fin - 9,
      fin,
    );

    // calcul de l'écart de température
    double? ecart;
    String message;

    if (moyenneDebut == null || moyenneFin == null) {
      message = 'Données insuffisantes pour calculer le réchauffement.';
    } else {
      ecart = moyenneFin - moyenneDebut;

      if (ecart > 0) {
        message =
            'La température moyenne a augmenté de ${ecart.toStringAsFixed(1)} °C entre les deux périodes.';
      } else if (ecart < 0) {
        message =
            'La température moyenne a diminué de ${ecart.abs().toStringAsFixed(1)} °C entre les deux périodes.';
      } else {
        message = 'La température moyenne est restée stable.';
      }
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // résumé du réchauffement et moyennes décennales
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (ecart != null)
                        Text(
                          '${ecart > 0 ? '+' : ''}${ecart.toStringAsFixed(1)} °C',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: ecart > 0
                                ? ThemeApplication.orange
                                : ThemeApplication.vert,
                          ),
                        ),
                      Flexible(
                        child: Text(
                          '$debut-${debut + 9} : '
                          '${moyenneDebut == null ? 'Indisponible' : '${moyenneDebut.toStringAsFixed(1)} °C'} / '
                          '${fin - 9}-$fin : '
                          '${moyenneFin == null ? 'Indisponible' : '${moyenneFin.toStringAsFixed(1)} °C'}',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 11,
                            color: ThemeApplication.texte2,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Text(message, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // choix du mode d'affichage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () {
                  changerAffichage(false);
                },
                icon: const Icon(Icons.grid_view),
                label: const Text('Cartes'),
                style: TextButton.styleFrom(
                  foregroundColor: !_afficherGraphique
                      ? ThemeApplication.vert
                      : ThemeApplication.texte2,
                ),
              ),

              TextButton.icon(
                onPressed: () {
                  changerAffichage(true);
                },
                icon: const Icon(Icons.show_chart),
                label: const Text('Graphique'),
                style: TextButton.styleFrom(
                  foregroundColor: _afficherGraphique
                      ? ThemeApplication.vert
                      : ThemeApplication.texte2,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // affichage du graphique ou de la grille
          Expanded(
            child: _afficherGraphique
                ? GraphiqueTemperature(
                    temperatures: donnees.temperaturesAnnuelles,
                  )
                : GrilleCartesAnnees(
                    temperatures: donnees.temperaturesAnnuelles,
                    relevesMensuels: donnees.relevesMensuels,
                  ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Source des données : NASA POWER',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: ThemeApplication.texte2),
          ),
        ],
      ),
    );
  }
}
