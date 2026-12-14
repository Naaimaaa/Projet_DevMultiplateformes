import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';

/// Modèle représentant la configuration physique d'une installation photovoltaïque.
class InstallationSolaire {
  const InstallationSolaire({
    this.surfaceM2 = ConstantesSolaires.surfaceParDefautM2,
    this.puissanceCreteKwc = ConstantesSolaires.puissanceParDefautKwc,
    this.rendementPanneau = ConstantesSolaires.rendementPanneau,
    this.ratioPerformance = ConstantesSolaires.ratioPerformance,
  });

  final double surfaceM2;
  final double puissanceCreteKwc;
  final double rendementPanneau;
  final double ratioPerformance;

  InstallationSolaire copierAvec({
    double? surfaceM2,
    double? puissanceCreteKwc,
    double? rendementPanneau,
    double? ratioPerformance,
  }) {
    return InstallationSolaire(
      surfaceM2: surfaceM2 ?? this.surfaceM2,
      puissanceCreteKwc: puissanceCreteKwc ?? this.puissanceCreteKwc,
      rendementPanneau: rendementPanneau ?? this.rendementPanneau,
      ratioPerformance: ratioPerformance ?? this.ratioPerformance,
    );
  }
}
