import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';

class PointProjectionAnnuelle {
  const PointProjectionAnnuelle({
    required this.annee,
    required this.gainAnnuelEur,
    required this.gainsCumulesEur,
    required this.bilanNetEur,
  });

  /// Numéro de l'année (0 = investissement initial, 1..N = exploitation).
  final int annee;

  /// Gain généré durant cette année (€).
  final double gainAnnuelEur;

  /// Total des gains cumulés depuis la mise en service (€).
  final double gainsCumulesEur;

  /// Gains cumulés moins le coût d'investissement initial (€).
  final double bilanNetEur;
}

class ResultatRentabilite {
  const ResultatRentabilite({
    required this.horizonAnnees,
    required this.coutInstallationEur,
    required this.productionAnnuelleKwh,
    required this.tauxAutoconsommation,
    required this.kwhAutoconsommes,
    required this.kwhInjectesSurplus,
    required this.economieAutoconsommationEur,
    required this.revenuReventeSurplusEur,
    required this.gainAnnuelTotalEur,
    required this.anneeAmortissement,
    required this.bilanNetEur,
    required this.projection,
  });

  /// Nombre d'années pour la projection (25 ans par défaut).
  final int horizonAnnees;

  /// Coût d'installation de l'installation (€).
  final double coutInstallationEur;

  /// Production annuelle estimée de l'installation (kWh).
  final double productionAnnuelleKwh;

  /// Taux d'autoconsommation (0.0 à 1.0).
  final double tauxAutoconsommation;

  /// Quantité d'énergie auto-consommée (kWh).
  final double kwhAutoconsommes;

  /// Quantité d'énergie injectée sur le réseau (kWh).
  final double kwhInjectesSurplus;
  
  /// Économie générée par l'autoconsommation (€).
  final double economieAutoconsommationEur;

  /// Revenu généré par la revente du surplus (€).  
  final double revenuReventeSurplusEur;

  /// Gain annuel total généré par l'installation (€).
  final double gainAnnuelTotalEur;

  /// Nombre d'années pour amortir l'installation, ou null si > [horizonAnnees].
  final double? anneeAmortissement;

  /// Bénéfice ou perte nette cumulée au bout de [horizonAnnees] (€).
  final double bilanNetEur;

  /// Série de points de l'année 0 à [horizonAnnees] pour le graphique.
  final List<PointProjectionAnnuelle> projection;

  bool get estRentable => anneeAmortissement != null;
}

class CalculateurRentabilite {
  CalculateurRentabilite._();

  /// Estime le coût d'investissement de référence selon la puissance crête (kWc).
  static double estimerCoutInstallationEur(double puissanceCreteKwc) {
    if (puissanceCreteKwc <= 0) return 0.0;
    return puissanceCreteKwc * ConstantesSolaires.coutReferenceParKwc;
  }

  /// Calcule la rentabilité financière sur [horizonAnnees] (25 ans par défaut).
  static ResultatRentabilite calculerRentabilite({
    required double productionAnnuelleKwh,
    required double coutInstallationEur,
    required double tauxAutoconsommation,
    required double tarifAchatKwhEur,
    double tarifRachatSurplusEur = ConstantesSolaires.tarifRachatSurplusEurKwh,
    int horizonAnnees = ConstantesSolaires.horizonProjectionAnnees,
  }) {
    final horizon = horizonAnnees < 1 ? 1 : horizonAnnees;

    final prod = productionAnnuelleKwh < 0 ? 0.0 : productionAnnuelleKwh;
    final cout = coutInstallationEur < 0 ? 0.0 : coutInstallationEur;
    final tauxAuto = tauxAutoconsommation.clamp(0.0, 1.0).toDouble();

    final kwhAutoconsommes = prod * tauxAuto;
    final kwhInjectes = prod * (1.0 - tauxAuto);

    final economieAuto = kwhAutoconsommes * tarifAchatKwhEur;
    final revenuSurplus = kwhInjectes * tarifRachatSurplusEur;
    final gainAnnuel = economieAuto + revenuSurplus;

    final projection = <PointProjectionAnnuelle>[
      PointProjectionAnnuelle(
        annee: 0,
        gainAnnuelEur: 0.0,
        gainsCumulesEur: 0.0,
        bilanNetEur: -cout,
      ),
    ];

    double cumule = 0.0;
    double? anneeAmortissement = cout == 0 ? 0.0 : null;

    for (int annee = 1; annee <= horizon; annee++) {
      final cumulePrecedent = cumule;
      cumule += gainAnnuel;
      final bilanNet = cumule - cout;

      if (anneeAmortissement == null && cumule >= cout && gainAnnuel > 0) {
        final fractionAnnee = (cout - cumulePrecedent) / gainAnnuel;
        anneeAmortissement = (annee - 1) + fractionAnnee;
      }

      projection.add(
        PointProjectionAnnuelle(
          annee: annee,
          gainAnnuelEur: gainAnnuel,
          gainsCumulesEur: cumule,
          bilanNetEur: bilanNet,
        ),
      );
    }

    return ResultatRentabilite(
      horizonAnnees: horizon,
      coutInstallationEur: cout,
      productionAnnuelleKwh: prod,
      tauxAutoconsommation: tauxAuto,
      kwhAutoconsommes: kwhAutoconsommes,
      kwhInjectesSurplus: kwhInjectes,
      economieAutoconsommationEur: economieAuto,
      revenuReventeSurplusEur: revenuSurplus,
      gainAnnuelTotalEur: gainAnnuel,
      anneeAmortissement: anneeAmortissement,
      bilanNetEur: cumule - cout,
      projection: projection,
    );
  }
}
