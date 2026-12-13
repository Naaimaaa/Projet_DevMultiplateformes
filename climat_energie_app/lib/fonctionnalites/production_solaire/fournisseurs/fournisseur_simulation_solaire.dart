import 'package:climat_energie_app/fonctionnalites/production_solaire/domaine/calculateur_solaire.dart';
import 'package:climat_energie_app/fonctionnalites/production_solaire/modeles/installation_solaire.dart';
import 'package:climat_energie_app/socle/fournisseurs/fournisseur_climat_solaire.dart';
import 'package:climat_energie_app/socle/modeles/donnees_nasa_power.dart';
import 'package:climat_energie_app/socle/modeles/lieu.dart';
import 'package:flutter/foundation.dart';


class FournisseurSimulationSolaire extends ChangeNotifier {
  InstallationSolaire _installation = const InstallationSolaire();
  DonneesNasaPower? _donneesNasa;
  Lieu? _lieuActif;
  bool _chargementEnCours = false;
  String? _erreur;
  ResultatProductionSolaire? _resultat;

  InstallationSolaire get installation => _installation;
  double get surfaceM2 => _installation.surfaceM2;
  double get puissanceCreteKwc => _installation.puissanceCreteKwc;
  Lieu? get lieuActif => _lieuActif;
  bool get chargementEnCours => _chargementEnCours;
  String? get erreur => _erreur;
  ResultatProductionSolaire? get resultat => _resultat;
  bool get aUnResultat => _resultat != null;

  /// Synchronise le simulateur avec l'état courant de [FournisseurClimatSolaire].
  /// Appelé automatiquement par ChangeNotifierProxyProvider lors d'un changement de ville.
  void synchroniserAvecClimat(FournisseurClimatSolaire fournisseurClimat) {
    final nouvelleDonnee = fournisseurClimat.donnees;
    final nouveauLieu = fournisseurClimat.lieuCharge;
    final nouveauChargement = fournisseurClimat.chargementEnCours;
    final nouvelleErreur = fournisseurClimat.erreur;

    final aChange = !identical(_donneesNasa, nouvelleDonnee) ||
        _lieuActif?.cleCache != nouveauLieu?.cleCache ||
        _chargementEnCours != nouveauChargement ||
        _erreur != nouvelleErreur;

    if (!aChange) return;

    _donneesNasa = nouvelleDonnee;
    _lieuActif = nouveauLieu;
    _chargementEnCours = nouveauChargement;
    _erreur = nouvelleErreur;
    _recalculer();
    notifyListeners();
  }

  /// Met à jour la surface en m² et recalcule la puissance crête et la production.
  void modifierSurfaceM2(double nouvelleSurfaceM2) {
    final surfaceBornee = nouvelleSurfaceM2.clamp(0.0, 10000.0).toDouble();
    final puissanceCalculee = CalculateurSolaire.surfaceVersPuissanceKwc(
      surfaceBornee,
      rendementPanneau: _installation.rendementPanneau,
    );

    _installation = _installation.copierAvec(
      surfaceM2: surfaceBornee,
      puissanceCreteKwc: puissanceCalculee,
    );
    _recalculer();
    notifyListeners();
  }

  /// Met à jour la puissance en kWc et recalcule la surface et la production.
  void modifierPuissanceKwc(double nouvellePuissanceKwc) {
    final puissanceBornee = nouvellePuissanceKwc.clamp(0.0, 2000.0).toDouble();
    final surfaceCalculee = CalculateurSolaire.puissanceKwcVersSurface(
      puissanceBornee,
      rendementPanneau: _installation.rendementPanneau,
    );

    _installation = _installation.copierAvec(
      surfaceM2: surfaceCalculee,
      puissanceCreteKwc: puissanceBornee,
    );
    _recalculer();
    notifyListeners();
  }

  /// Met à jour le rendement des panneaux (ex: 0.20 pour 20 %) et ajuste la surface
  /// nécessaire pour conserver la puissance crête actuelle.
  void modifierRendementPanneau(double nouveauRendement) {
    final rendementBorne = nouveauRendement.clamp(0.05, 0.40).toDouble();
    final surfaceCalculee = CalculateurSolaire.puissanceKwcVersSurface(
      _installation.puissanceCreteKwc,
      rendementPanneau: rendementBorne,
    );

    _installation = _installation.copierAvec(
      surfaceM2: surfaceCalculee,
      rendementPanneau: rendementBorne,
    );
    _recalculer();
    notifyListeners();
  }

  void _recalculer() {
    if (_donneesNasa == null) {
      _resultat = null;
      return;
    }
    _resultat = CalculateurSolaire.calculerProduction(
      installation: _installation,
      donneesNasa: _donneesNasa!,
    );
  }
}
