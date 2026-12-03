import 'package:flutter/foundation.dart';

import '../services/service_stockage.dart';

class FournisseurParametres extends ChangeNotifier {
  FournisseurParametres(this.serviceStockage);

  final ServiceStockage serviceStockage;

  Future<void> chargerParametres() async {}
}