import 'package:flutter/foundation.dart';

import '../services/service_stockage.dart';

class FournisseurLieu extends ChangeNotifier {
  FournisseurLieu(this.serviceStockage);

  final ServiceStockage serviceStockage;

  Future<void> chargerFavoris() async {}
}