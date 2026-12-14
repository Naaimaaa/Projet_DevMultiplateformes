import 'package:climat_energie_app/fonctionnalites/rentabilite/domaine/calculateur_rentabilite.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculateurRentabilite', () {
    late double tarifAchatCre;
    late double tarifReventeSurplus;

    setUp(() {
      tarifAchatCre = 0.2016;
      tarifReventeSurplus = 0.0110;
    });

    test('calcule un amortissement inférieur à 25 ans pour un scénario rentable', () {
      // Production : 4 000 kWh/an, coût : 7 500 €, autoconsommation : 70 %
      // Gain annuel : (2800 * 0.2016) + (1200 * 0.0110) = 564.48 + 13.2 = 577.68 €/an
      // Payback attendu : 7500 / 577.68 ≈ 12.99 ans
      final resultat = CalculateurRentabilite.calculerRentabilite(
        productionAnnuelleKwh: 4000.0,
        coutInstallationEur: 7500.0,
        tauxAutoconsommation: 0.70,
        tarifAchatKwhEur: tarifAchatCre,
        tarifRachatSurplusEur: tarifReventeSurplus,
      );

      expect(resultat.gainAnnuelTotalEur, closeTo(577.68, 1e-2));
      expect(resultat.estRentable, isTrue);
      expect(resultat.anneeAmortissement, isNotNull);
      expect(resultat.anneeAmortissement!, closeTo(12.99, 0.05));
      expect(resultat.bilanNetEur, greaterThan(0.0));
      expect(resultat.projection.length, 26);
    });

    test('signale un amortissement supérieur à 25 ans pour un scénario non rentable', () {
      // Production faible : 1 500 kWh/an, coût élevé : 12 000 €, autoconsommation : 30 %
      // Gain annuel : (450 * 0.2016) + (1050 * 0.0110) = 90.72 + 11.55 = 102.27 €/an
      // Sur 25 ans : 2 556.75 € < 12 000 € -> non amorti
      final resultat = CalculateurRentabilite.calculerRentabilite(
        productionAnnuelleKwh: 1500.0,
        coutInstallationEur: 12000.0,
        tauxAutoconsommation: 0.30,
        tarifAchatKwhEur: tarifAchatCre,
        tarifRachatSurplusEur: tarifReventeSurplus,
      );

      expect(resultat.gainAnnuelTotalEur, closeTo(102.27, 1e-2));
      expect(resultat.estRentable, isFalse);
      expect(resultat.anneeAmortissement, isNull);
      expect(resultat.bilanNetEur, lessThan(0.0));
    });
  });
}
