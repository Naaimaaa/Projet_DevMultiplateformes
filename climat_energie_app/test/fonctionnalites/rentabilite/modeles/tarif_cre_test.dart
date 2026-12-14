import 'package:climat_energie_app/fonctionnalites/rentabilite/modeles/tarif_cre.dart';
import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TarifCre', () {
    test('TarifCre.secours initialise les valeurs de repli par défaut', () {
      final tarif = TarifCre.secours();

      expect(tarif.prixKwhTtc, ConstantesSolaires.tarifAchatCreSecoursEurKwh);
      expect(tarif.dateReference, ConstantesSolaires.dateTarifCreSecours);
      expect(tarif.estDepuisApi, isFalse);
      expect(tarif.puissanceSouscriteKva, 6);
      expect(tarif.raisonRepli, isNull);
    });

    test('TarifCre.secours conserve le motif de repli fourni', () {
      final tarif = TarifCre.secours(raisonRepli: 'Hors-ligne');

      expect(tarif.estDepuisApi, isFalse);
      expect(tarif.raisonRepli, 'Hors-ligne');
    });

    test('le constructeur principal affecte les propriétés avec 6 kVA par défaut', () {
      const tarif = TarifCre(
        prixKwhTtc: 0.2516,
        dateReference: '2025-02-01',
        estDepuisApi: true,
      );

      expect(tarif.prixKwhTtc, 0.2516);
      expect(tarif.dateReference, '2025-02-01');
      expect(tarif.estDepuisApi, isTrue);
      expect(tarif.puissanceSouscriteKva, 6);
      expect(tarif.raisonRepli, isNull);
    });
  });
}
