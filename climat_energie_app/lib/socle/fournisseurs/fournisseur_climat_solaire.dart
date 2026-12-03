import 'package:flutter/foundation.dart';

import '../services/service_nasa_power.dart';

class FournisseurClimatSolaire extends ChangeNotifier {
  FournisseurClimatSolaire(this.serviceNasaPower);

  final ServiceNasaPower serviceNasaPower;
}