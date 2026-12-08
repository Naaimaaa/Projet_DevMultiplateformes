import 'package:flutter/foundation.dart';

import '../modeles/lieu.dart';
import '../services/service_localisation.dart';
import '../services/service_stockage.dart';

class FournisseurLieu extends ChangeNotifier {
  FournisseurLieu(
    this._serviceStockage,
    this._serviceLocalisation, {
    Lieu? lieuInitial,
  }) : _lieuActuel = lieuInitial ?? _orleansParDefaut {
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

  Lieu _lieuActuel;
  List<Lieu> _favoris = [];
  bool _localisationEnCours = false;
  String? _erreurLocalisation;

  Lieu get lieuActuel => _lieuActuel;
  List<Lieu> get favoris => List.unmodifiable(_favoris); // unmodifiable pour éviter les modifications directes
  bool get localisationEnCours => _localisationEnCours;
  String? get erreurLocalisation => _erreurLocalisation;

  bool get estLieuActuelFavori =>
      _favoris.any((f) => f.cleCache == _lieuActuel.cleCache);

  /// Change le lieu actif et synchronise son statut favori
  void selectionnerLieu(Lieu nouveauLieu) {
    final dejaFavori =
        _favoris.any((f) => f.cleCache == nouveauLieu.cleCache);
    _lieuActuel = nouveauLieu.copierAvec(estFavori: dejaFavori);
    _erreurLocalisation = null;
    notifyListeners();
  }

  /// Ajoute ou retire un lieu des favoris et sauvegarde sur disque
  Future<void> basculerFavori([Lieu? lieuCible]) async {
    final lieu = lieuCible ?? _lieuActuel;
    final index = _favoris.indexWhere((f) => f.cleCache == lieu.cleCache);

    if (index >= 0) {
      _favoris.removeAt(index);
    } else {
      _favoris.add(lieu.copierAvec(estFavori: true));
    }

    // On vérifie si le lieu actuel est celui qui a été modifié dans les favoris pour mettre à jour son statut
    if (_lieuActuel.cleCache == lieu.cleCache) {
      _lieuActuel = _lieuActuel.copierAvec(estFavori: index < 0);
    }

    await _serviceStockage.sauvegarderFavoris(_favoris);
    notifyListeners();
  }

  /// Utilise le GPS pour définir la position actuelle comme lieu actif
  Future<bool> utiliserPositionActuelle() async {
    _localisationEnCours = true;
    _erreurLocalisation = null;
    notifyListeners();

    try {
      final pos = await _serviceLocalisation.obtenirPositionActuelle();
      final lieuGps = Lieu(
        nom: 'Ma position (${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)})',
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      selectionnerLieu(lieuGps);
      return true;
    } catch (e) {
      _erreurLocalisation = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _localisationEnCours = false;
      notifyListeners();
    }
  }
}
