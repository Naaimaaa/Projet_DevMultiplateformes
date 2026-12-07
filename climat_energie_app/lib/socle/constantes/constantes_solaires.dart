class ConstantesSolaires {
  ConstantesSolaires._();

  // Hypothèses techniques (Page 3 : Production solaire)
  /// Rendement moyen des panneaux photovoltaïques modernes (20 % -> 0,20 kWc/m²)
  static const double rendementPanneau = 0.20;

  /// Ratio de performance tenant compte des pertes (onduleur, câbles, température, encrassement)
  static const double ratioPerformance = 0.80;

  /// Valeurs par défaut proposées dans le formulaire de simulation
  static const double surfaceParDefautM2 = 15.0;
  static const double puissanceParDefautKwc = 3.0;

  // Hypothèses financières (Page 4 : Rentabilité)
  /// Coût moyen de référence en France pour une installation résidentielle (2 500 € / kWc)
  static const double coutReferenceParKwc = 2500.0;

  /// Taux d'autoconsommation par défaut (70 %)
  static const double tauxAutoconsommationParDefaut = 0.70;

  /// Tarif de rachat du surplus (obligation d'achat EDF OA <= 9 kWc)
  static const double tarifRachatSurplusEurKwh = 0.0400;
  static const String dateTarifRachatSurplus = 'février 2026';

  /// Tarif réglementé de secours si l'API data.gouv.fr est inaccessible hors-ligne
  static const double tarifAchatCreSecoursEurKwh = 0.2016;
  static const String dateTarifCreSecours = 'février 2026';

  /// Horizon de projection du graphique d'amortissement (= durée de vie des panneaux photovoltaïques)
  static const int horizonProjectionAnnees = 25;
}
