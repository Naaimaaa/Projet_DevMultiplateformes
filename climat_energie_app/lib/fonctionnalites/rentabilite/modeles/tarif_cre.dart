import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';

class TarifCre {
  const TarifCre({
    required this.prixKwhTtc,
    required this.dateReference,
    required this.estDepuisApi,
    this.puissanceSouscriteKva = 6,
    this.raisonRepli,
  });

  /// Tarif de repli utilisé hors-ligne ou en cas d'indisponibilité de data.gouv.fr.
  factory TarifCre.secours({String? raisonRepli}) {
    return TarifCre(
      prixKwhTtc: ConstantesSolaires.tarifAchatCreSecoursEurKwh,
      dateReference: ConstantesSolaires.dateTarifCreSecours,
      estDepuisApi: false,
      raisonRepli: raisonRepli,
    );
  }

  /// Prix TTC du kWh électrique acheté au réseau (€/kWh), option Base.
  final double prixKwhTtc;

  /// Date de validité ou d'entrée en vigueur du tarif.
  final String dateReference;

  /// Indique si la donnée provient en direct de l'API data.gouv.fr (true)
  /// ou de la constante locale de secours (false).
  final bool estDepuisApi;

  /// Puissance de compteur de référence (ex. 6 kVA résidentiel standard).
  final int puissanceSouscriteKva;

  /// Motif du recours au tarif local, s'il remplace une réponse API indisponible.
  final String? raisonRepli;
}
