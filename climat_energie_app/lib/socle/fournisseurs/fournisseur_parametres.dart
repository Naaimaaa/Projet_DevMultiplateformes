import 'package:flutter/foundation.dart';

import '../services/service_stockage.dart';

class FournisseurParametres extends ChangeNotifier {
  FournisseurParametres(this._serviceStockage)
      : _cleApiFirms = _serviceStockage.lireCleFirms();

  final ServiceStockage _serviceStockage;

  String _cleApiFirms;

  String get cleApiFirms => _cleApiFirms;
  bool get aUneCleFirms => _cleApiFirms.trim().isNotEmpty;

  Future<void> mettreAJourCleFirms(String nouvelleCle) async {
    final nettoyee = nouvelleCle.trim();
    await _serviceStockage.sauvegarderCleFirms(nettoyee);
    _cleApiFirms = _serviceStockage.lireCleFirms();
    notifyListeners();
  }
}
