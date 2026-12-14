import 'package:climat_energie_app/fonctionnalites/production_solaire/modeles/installation_solaire.dart';
import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';
import 'package:climat_energie_app/socle/modeles/donnees_nasa_power.dart';

/// Résultat complet d'une simulation de production photovoltaïque.
class ResultatProductionSolaire {
  const ResultatProductionSolaire({
    required this.productionAnnuelleKwh,
    required this.productionMensuelleKwh,
    required this.irradianceMoyenneAnnuelleKwhM2Jour,
    required this.productibleSpecifiqueKwhParKwc,
  });

  /// Production électrique totale estimée sur une année complète (kWh/an).
  final double productionAnnuelleKwh;

  /// Production électrique estimée par mois (clé = 1 à 12, valeur = kWh).
  final Map<int, double> productionMensuelleKwh;

  /// Irradiance solaire moyenne annuelle sur le site (kWh/m²/jour).
  final double irradianceMoyenneAnnuelleKwhM2Jour;

  /// Productible spécifique annuel (kWh produits par kWc installé et par an).
  final double productibleSpecifiqueKwhParKwc;
}

/// Fonctions pures de dimensionnement et de calcul de production photovoltaïque.
class CalculateurSolaire {
  CalculateurSolaire._();

  /// Durée moyenne de chaque mois (incluant 28,25 jours pour février).
  static const Map<int, double> joursParMois = {
    1: 31.0,
    2: 28.25,
    3: 31.0,
    4: 30.0,
    5: 31.0,
    6: 30.0,
    7: 31.0,
    8: 31.0,
    9: 30.0,
    10: 31.0,
    11: 30.0,
    12: 31.0,
  };

  /// Convertit une surface de panneaux (m²) en puissance crête (kWc).
  static double surfaceVersPuissanceKwc(
    double surfaceM2, {
    double rendementPanneau = ConstantesSolaires.rendementPanneau,
  }) {
    if (surfaceM2 <= 0 || rendementPanneau <= 0) return 0.0;
    return surfaceM2 * rendementPanneau;
  }

  /// Convertit une puissance crête (kWc) en surface de panneaux (m²).
  static double puissanceKwcVersSurface(
    double puissanceKwc, {
    double rendementPanneau = ConstantesSolaires.rendementPanneau,
  }) {
    if (puissanceKwc <= 0 || rendementPanneau <= 0) return 0.0;
    return puissanceKwc / rendementPanneau;
  }

  /// Calcule la production mensuelle et annuelle à partir des relevés NASA POWER.
  static ResultatProductionSolaire calculerProduction({
    required InstallationSolaire installation,
    required DonneesNasaPower donneesNasa,
  }) {
    final sommeParMois = <int, double>{for (int m = 1; m <= 12; m++) m: 0.0};
    final compteurParMois = <int, int>{for (int m = 1; m <= 12; m++) m: 0};

    for (final releve in donneesNasa.relevesMensuels) {
      if (releve.mois >= 1 && releve.mois <= 12) {
        sommeParMois[releve.mois] =
            sommeParMois[releve.mois]! + releve.irradianceKwhM2Jour;
        compteurParMois[releve.mois] = compteurParMois[releve.mois]! + 1;
      }
    }

    final productionMensuelle = <int, double>{};
    double productionAnnuelle = 0.0;
    double sommeIrradiancePonderee = 0.0;
    double totalJours = 0.0;

    for (int mois = 1; mois <= 12; mois++) {
      final nbReleves = compteurParMois[mois]!;
      final irradianceMoyenneMois =
          nbReleves > 0 ? sommeParMois[mois]! / nbReleves : 0.0;
      final nbJours = joursParMois[mois]!;

      final kwhMois = installation.puissanceCreteKwc *
          irradianceMoyenneMois *
          installation.ratioPerformance *
          nbJours;

      productionMensuelle[mois] = kwhMois;
      productionAnnuelle += kwhMois;
      sommeIrradiancePonderee += irradianceMoyenneMois * nbJours;
      totalJours += nbJours;
    }

    final irradianceAnnuelleMoyenne =
        totalJours > 0 ? sommeIrradiancePonderee / totalJours : 0.0;

    final productibleSpecifique = installation.puissanceCreteKwc > 0
        ? productionAnnuelle / installation.puissanceCreteKwc
        : 0.0;

    return ResultatProductionSolaire(
      productionAnnuelleKwh: productionAnnuelle,
      productionMensuelleKwh: Map.unmodifiable(productionMensuelle),
      irradianceMoyenneAnnuelleKwhM2Jour: irradianceAnnuelleMoyenne,
      productibleSpecifiqueKwhParKwc: productibleSpecifique,
    );
  }
}
