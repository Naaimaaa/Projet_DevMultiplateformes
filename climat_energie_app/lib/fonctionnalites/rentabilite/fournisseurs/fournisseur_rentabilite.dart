import 'package:climat_energie_app/fonctionnalites/production_solaire/fournisseurs/fournisseur_simulation_solaire.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/domaine/calculateur_rentabilite.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/modeles/tarif_cre.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/services/service_tarif_cre.dart';
import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';
import 'package:flutter/foundation.dart';

class FournisseurRentabilite extends ChangeNotifier {
  FournisseurRentabilite(this._serviceTarifCre);

  static const double tarifRachatSurplusMaxEur = 2.0;

  final ServiceTarifCre _serviceTarifCre;

  int _horizonProjectionAnnees = ConstantesSolaires.horizonProjectionAnnees;

  TarifCre _tarifCre = TarifCre.secours();
  bool _chargementTarifEnCours = false;
  bool _tarifDejaCharge = false;

  double _puissanceKwcActuelle = ConstantesSolaires.puissanceParDefautKwc;
  double _productionAnnuelleKwh = 0.0;
  bool _aUneProduction = false;

  double _coutInstallationEur =
      CalculateurRentabilite.estimerCoutInstallationEur(
    ConstantesSolaires.puissanceParDefautKwc,
  );
  bool _coutPersonnaliseParDevis = false;
  double _tauxAutoconsommation =
      ConstantesSolaires.tauxAutoconsommationParDefaut;

  double _tarifRachatSurplusEur = ConstantesSolaires.tarifRachatSurplusEurKwh;
  bool _tarifReventePersonnalise = false;

  ResultatRentabilite? _resultat;

  int get horizonProjectionAnnees => _horizonProjectionAnnees;
  TarifCre get tarifCre => _tarifCre;
  bool get chargementTarifEnCours => _chargementTarifEnCours;
  double get puissanceKwcActuelle => _puissanceKwcActuelle;
  double get coutInstallationEur => _coutInstallationEur;
  bool get coutPersonnaliseParDevis => _coutPersonnaliseParDevis;
  double get tarifRachatSurplusEur => _tarifRachatSurplusEur;
  bool get tarifReventePersonnalise => _tarifReventePersonnalise;
  double get tauxAutoconsommation => _tauxAutoconsommation;
  ResultatRentabilite? get resultat => _resultat;
  bool get aUnResultat => _resultat != null;

  /// Charge le tarif réglementé CRE en vigueur au démarrage.
  Future<void> initialiserTarifCre() async {
    if (_tarifDejaCharge || _chargementTarifEnCours) return;
    _chargementTarifEnCours = true;
    notifyListeners();

    _tarifCre = await _serviceTarifCre.recupererTarifBaseEnVigueur();
    _tarifDejaCharge = true;
    _chargementTarifEnCours = false;
    _recalculer();
    notifyListeners();
  }

  /// Synchronise le calcul financier avec l'installation et la production
  /// issues de [FournisseurSimulationSolaire].
  void synchroniserAvecSimulation(FournisseurSimulationSolaire simulation) {
    final nouvellePuissance = simulation.puissanceCreteKwc;
    final nouveauResultatProd = simulation.resultat;
    final nouvelleProdKwh = nouveauResultatProd?.productionAnnuelleKwh ?? 0.0;
    final nouvelleDisponibilite = nouveauResultatProd != null;

    final nouveauCoutEstime = _coutPersonnaliseParDevis
        ? _coutInstallationEur
        : CalculateurRentabilite.estimerCoutInstallationEur(nouvellePuissance);

    final aChange = _puissanceKwcActuelle != nouvellePuissance ||
        _productionAnnuelleKwh != nouvelleProdKwh ||
        _aUneProduction != nouvelleDisponibilite ||
        _coutInstallationEur != nouveauCoutEstime;

    if (!aChange) return;

    _puissanceKwcActuelle = nouvellePuissance;
    _productionAnnuelleKwh = nouvelleProdKwh;
    _aUneProduction = nouvelleDisponibilite;
    _coutInstallationEur = nouveauCoutEstime;
    _recalculer();
    notifyListeners();
  }

  /// Permet à l'utilisateur de modifier l'horizon de projection (entre 10 et 40 ans).
  void modifierHorizonProjectionAnnees(int nouvelHorizon) {
    _horizonProjectionAnnees = nouvelHorizon.clamp(10, 40);
    _recalculer();
    notifyListeners();
  }

  /// Permet à l'utilisateur d'entrer le montant réel de son devis (€).
  void modifierCoutDevisEur(double nouveauCoutEur) {
    _coutInstallationEur = nouveauCoutEur.clamp(0.0, 1000000.0).toDouble();
    _coutPersonnaliseParDevis = true;
    _recalculer();
    notifyListeners();
  }

  /// Revient à l'estimation automatique basée sur la puissance de l'installation.
  void reinitialiserCoutEstime() {
    _coutPersonnaliseParDevis = false;
    _coutInstallationEur =
        CalculateurRentabilite.estimerCoutInstallationEur(_puissanceKwcActuelle);
    _recalculer();
    notifyListeners();
  }

  /// Permet à l'utilisateur de personnaliser le tarif de revente du surplus (€/kWh).
  void modifierTarifRachatSurplusEur(double nouveauTarifEur) {
    final borne = nouveauTarifEur.clamp(0.0, tarifRachatSurplusMaxEur).toDouble();
    _tarifRachatSurplusEur = (borne * 10000).roundToDouble() / 10000;
    _tarifReventePersonnalise = true;
    _recalculer();
    notifyListeners();
  }

  /// Revient au tarif de rachat EDF OA de référence.
  void reinitialiserTarifRachatSurplus() {
    _tarifReventePersonnalise = false;
    _tarifRachatSurplusEur = ConstantesSolaires.tarifRachatSurplusEurKwh;
    _recalculer();
    notifyListeners();
  }

  /// Met à jour la part d'électricité autoconsommée (entre 0.0 et 1.0).
  void modifierTauxAutoconsommation(double nouveauTaux) {
    _tauxAutoconsommation = nouveauTaux.clamp(0.0, 1.0).toDouble();
    _recalculer();
    notifyListeners();
  }

  void _recalculer() {
    if (!_aUneProduction) {
      _resultat = null;
      return;
    }

    _resultat = CalculateurRentabilite.calculerRentabilite(
      horizonAnnees: _horizonProjectionAnnees,
      productionAnnuelleKwh: _productionAnnuelleKwh,
      coutInstallationEur: _coutInstallationEur,
      tarifRachatSurplusEur: _tarifRachatSurplusEur,
      tauxAutoconsommation: _tauxAutoconsommation,
      tarifAchatKwhEur: _tarifCre.prixKwhTtc,
    );
  }
}
