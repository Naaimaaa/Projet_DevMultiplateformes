import 'package:flutter/foundation.dart';

import '../../../socle/modeles/lieu.dart';
import '../modeles/detection_feu.dart';
import '../services/service_nasa_firms.dart';

class FournisseurFeux extends ChangeNotifier {
  final ServiceNasaFirms _serviceNasaFirms;

  FournisseurFeux(this._serviceNasaFirms);

  List<DetectionFeu> _detections = [];
  bool _chargementEnCours = false;
  String? _erreur;
  bool _rechercheEffectuee = false;

  // getters
  List<DetectionFeu> get detections => _detections;
  bool get chargementEnCours => _chargementEnCours;
  String? get erreur => _erreur;
  bool get rechercheEffectuee => _rechercheEffectuee;

  /// récupère les détections pour le lieu et la période sélectionnés
  /// met à jour les données et les états de l'interface
  Future<void> rechercherDetections(Lieu lieu, DateTime dateDebut, DateTime dateFin, String cleApi) async {
    _chargementEnCours = true;
    _erreur = null;
    _detections = [];

    notifyListeners();

    try {
      _detections = await _serviceNasaFirms.recupererDetections(lieu, dateDebut, dateFin, cleApi);
    } catch (e) {
      _erreur = e.toString();
    } finally {
      _chargementEnCours = false;
      _rechercheEffectuee = true;

      notifyListeners();
    }
  }
}