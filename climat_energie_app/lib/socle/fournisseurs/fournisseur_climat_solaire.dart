import 'package:flutter/foundation.dart';

import '../modeles/donnees_nasa_power.dart';
import '../modeles/lieu.dart';
import '../services/service_nasa_power.dart';

class FournisseurClimatSolaire extends ChangeNotifier {
  FournisseurClimatSolaire(this._serviceNasaPower);

  final ServiceNasaPower _serviceNasaPower;

  Lieu? _lieuCharge;
  DonneesNasaPower? _donnees;
  bool _depuisCache = false;
  bool _chargementEnCours = false;
  String? _erreur;

  Lieu? get lieuCharge => _lieuCharge;
  DonneesNasaPower? get donnees => _donnees;
  bool get depuisCache => _depuisCache;
  bool get chargementEnCours => _chargementEnCours;
  String? get erreur => _erreur;
  bool get aDesDonnees => _donnees != null;

  /// Charge les données NASA POWER pour [lieu] (depuis le cache ou l'API).
  /// Ne relance rien si [lieu] est déjà chargé (sauf si [forcerRafraichissement] = true).
  Future<void> chargerPourLieu(
    Lieu lieu, {
    bool forcerRafraichissement = false,
  }) async {
    // Evite le rechargement inutile si le lieu est déjà chargé et que l'on ne force pas le rafraîchissement
    if (!forcerRafraichissement &&
        _lieuCharge?.cleCache == lieu.cleCache &&
        _donnees != null) {
      return;
    }

    _lieuCharge = lieu;
    _chargementEnCours = true;
    _erreur = null;
    notifyListeners();

    try {
      final resultat = await _serviceNasaPower.recupererDonnees(
        lieu,
        forcerRafraichissement: forcerRafraichissement,
      );
      _donnees = resultat.donnees;
      _depuisCache = resultat.depuisCache;
    } catch (e) {
      _erreur = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _chargementEnCours = false;
      notifyListeners();
    }
  }
}
