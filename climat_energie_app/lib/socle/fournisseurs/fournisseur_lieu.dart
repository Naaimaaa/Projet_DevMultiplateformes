import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../fonctionnalites/recherche_lieu/services/service_nominatim.dart';
import '../modeles/lieu.dart';
import '../services/service_localisation.dart';
import '../services/service_stockage.dart';

class FournisseurLieu extends ChangeNotifier {
  FournisseurLieu(
    this._serviceStockage,
    this._serviceLocalisation, {
    ServiceNominatim? serviceNominatim,
    Lieu? lieuInitial,
  }) : _serviceNominatim = serviceNominatim ?? ServiceNominatim(),
       _lieuActuel = lieuInitial ?? _orleansParDefaut {
    _favoris = _serviceStockage.lireFavoris();
  }

  static const Lieu _orleansParDefaut = Lieu(
    nom: 'Orléans',
    pays: 'France',
    latitude: 47.9029,
    longitude: 1.9093,
  );

  final ServiceStockage _serviceStockage;
  final ServiceLocalisation _serviceLocalisation;
  final ServiceNominatim _serviceNominatim;

  Lieu _lieuActuel;
  List<Lieu> _favoris = [];
  // Sert à faire attendre chaque sauvegarde que la précédente soit terminée.
  Future<void> _attenteModificationsFavoris = Future<void>.value();
  bool _localisationEnCours = false;
  String? _erreurLocalisation;

  Lieu get lieuActuel => _lieuActuel;
  List<Lieu> get favoris => List.unmodifiable(
    _favoris,
  ); // unmodifiable pour éviter les modifications directes
  bool get localisationEnCours => _localisationEnCours;
  String? get erreurLocalisation => _erreurLocalisation;

  bool get estLieuActuelFavori =>
      _favoris.any((f) => f.cleCache == _lieuActuel.cleCache);

  /// Change le lieu actif et synchronise son statut favori
  void selectionnerLieu(Lieu nouveauLieu) {
    final dejaFavori = _favoris.any((f) => f.cleCache == nouveauLieu.cleCache);
    _lieuActuel = nouveauLieu.copierAvec(estFavori: dejaFavori);
    _erreurLocalisation = null;
    notifyListeners();
  }

  /// Définit le lieu actif à partir de coordonnées GPS (ex. clic sur la carte)
  /// en tentant de résoudre son nom via Nominatim.
  Future<void> selectionnerParCoordonnees(
    double latitude,
    double longitude,
  ) async {
    _localisationEnCours = true;
    _erreurLocalisation = null;
    notifyListeners();

    try {
      selectionnerLieu(await determinerLieuParCoordonnees(latitude, longitude));
    } finally {
      _localisationEnCours = false;
      notifyListeners();
    }
  }

  /// Résout des coordonnées en lieu sans modifier le lieu actif.
  Future<Lieu> determinerLieuParCoordonnees(
    double latitude,
    double longitude,
  ) async {
    final lieuNomme = await _serviceNominatim.trouverLieuParCoordonnees(
      latitude,
      longitude,
    );
    return lieuNomme ??
        Lieu(
          nom:
              'Position (${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)})',
          latitude: latitude,
          longitude: longitude,
        );
  }

  /// Recherche des lieux via Nominatim
  Future<List<Lieu>> rechercherLieux(String requete) {
    return _serviceNominatim.rechercherVilles(requete);
  }

  /// Ajoute ou retire un lieu des favoris et sauvegarde sur disque
  Future<void> basculerFavori([Lieu? lieuCible]) async {
    final lieu = lieuCible ?? _lieuActuel;
    // Ce signal marque la fin de cette opération pour la prochaine dans la file.
    final tourSuivant = Completer<void>();
    final tourPrecedent = _attenteModificationsFavoris;
    _attenteModificationsFavoris = tourSuivant.future;

    try {
      await tourPrecedent;
      // Recalcule la liste après l'opération précédente pour conserver ses changements.
      final favorisModifies = List<Lieu>.of(_favoris);
      final index = favorisModifies.indexWhere(
        (favori) => favori.cleCache == lieu.cleCache,
      );

      if (index >= 0) {
        favorisModifies.removeAt(index);
      } else {
        favorisModifies.add(lieu.copierAvec(estFavori: true));
      }

      // L’état visible ne change qu’une fois la sauvegarde confirmée.
      await _serviceStockage.sauvegarderFavoris(favorisModifies);
      _favoris = favorisModifies;
      if (_lieuActuel.cleCache == lieu.cleCache) {
        _lieuActuel = _lieuActuel.copierAvec(estFavori: index < 0);
      }
      notifyListeners();
    } finally {
      // Libère l'opération suivante, même si la sauvegarde échoue.
      tourSuivant.complete();
    }
  }

  /// Utilise le GPS pour définir la position actuelle comme lieu actif
  Future<bool> utiliserPositionActuelle() async {
    _localisationEnCours = true;
    _erreurLocalisation = null;
    notifyListeners();

    try {
      selectionnerLieu(await determinerLieuDepuisPositionActuelle());
      return true;
    } catch (e) {
      _erreurLocalisation = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _localisationEnCours = false;
      notifyListeners();
    }
  }

  /// Résout la position GPS en lieu sans modifier le lieu actif.
  Future<Lieu> determinerLieuDepuisPositionActuelle() async {
    final position = await _serviceLocalisation.obtenirPositionActuelle();
    final lieuNomme = await _serviceNominatim.trouverLieuParCoordonnees(
      position.latitude,
      position.longitude,
    );
    return lieuNomme ??
        Lieu(
          nom:
              'Ma position (${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)})',
          latitude: position.latitude,
          longitude: position.longitude,
        );
  }
}
