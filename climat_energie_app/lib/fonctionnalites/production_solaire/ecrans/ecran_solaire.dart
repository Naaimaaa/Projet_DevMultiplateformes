import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../socle/fournisseurs/fournisseur_climat_solaire.dart';
import '../../../socle/fournisseurs/fournisseur_lieu.dart';
import '../../../socle/theme/theme_application.dart';
import '../../../socle/widgets/vues_etat/vue_aucun_resultat.dart';
import '../../../socle/widgets/vues_etat/vue_chargement.dart';
import '../../../socle/widgets/vues_etat/vue_erreur.dart';
import '../fournisseurs/fournisseur_simulation_solaire.dart';
import '../widgets/carte_indicateurs_solaires.dart';
import '../widgets/formulaire_installation_solaire.dart';
import '../widgets/graphique_production_mensuelle.dart';

class EcranSolaire extends StatelessWidget {
  const EcranSolaire({super.key});

  void _rechargerDonnees(BuildContext context) {
    final lieu = context.read<FournisseurLieu>().lieuActuel;
    context
        .read<FournisseurClimatSolaire>()
        .chargerPourLieu(lieu, forcerRafraichissement: true);
  }

  @override
  Widget build(BuildContext context) {
    final simulation = context.watch<FournisseurSimulationSolaire>();

    if (simulation.chargementEnCours) {
      return const VueChargement();
    }

    if (simulation.erreur != null && !simulation.aUnResultat) {
      return VueErreur(
        message: simulation.erreur!,
        reessayer: () => _rechargerDonnees(context),
      );
    }

    final resultat = simulation.resultat;
    if (resultat == null) {
      return VueAucunResultat(
        message: 'Aucune donnée d\'irradiation disponible pour ce lieu.',
        reessayer: () => _rechargerDonnees(context),
      );
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FormulaireInstallationSolaire(
            installation: simulation.installation,
            onSurfaceModifiee: simulation.modifierSurfaceM2,
            onPuissanceModifiee: simulation.modifierPuissanceKwc,
            onRendementModifie: simulation.modifierRendementPanneau,
          ),
          const SizedBox(height: 12),
          CarteIndicateursSolaires(resultat: resultat),
          const SizedBox(height: 12),
          GraphiqueProductionMensuelle(
            productionMensuelleKwh: resultat.productionMensuelleKwh,
          ),
          const SizedBox(height: 12),
          const Text(
            'Source des données solaires : NASA POWER (ALLSKY_SFC_SW_DWN)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: ThemeApplication.texte2),
          ),
        ],
      ),
    );
  }
}
