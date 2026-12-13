import '../modeles/detection_feu.dart';

class CalculateurFeux {

  /// compte le nombre de détections pour chaque jour
  /// retourne une Map associant chaque date à son nombre de détections
  static Map<DateTime, int> compterParJour(List<DetectionFeu> detections) {
    final Map<DateTime, int> compteur = {};

    for (DetectionFeu detection in detections) {
      DateTime date = detection.date;

      if (compteur.containsKey(date)) {
        compteur[date] = compteur[date]! + 1;
      } else {
        compteur[date] = 1;
      }
    }
    return compteur;
  }

  /// recherche le jour ayant le plus de détections
  /// retourne sa date 
  static DateTime? jourPlusActif(Map<DateTime, int> compteur) {
    DateTime? jourMax;
    int maximum = 0;

    for (DateTime date in compteur.keys) {
      if (compteur[date]! > maximum) {
        maximum = compteur[date]!;
        jourMax = date;
      }
    }

    return jourMax;
  }

  /// recherche la puissance radiative maximale parmi les détections
  /// retourne le FRP maximal 
  static double? frpMaximal(List<DetectionFeu> detections) {
    double? maximum;

    for (DetectionFeu detection in detections) {
      double? frp = detection.frp;

      if (frp != null) {
        if (maximum == null || frp > maximum) {
          maximum = frp;
        }
      }
    }

    return maximum;
  }
}