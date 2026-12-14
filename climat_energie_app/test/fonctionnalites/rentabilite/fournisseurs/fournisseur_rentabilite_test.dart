import 'package:climat_energie_app/fonctionnalites/rentabilite/fournisseurs/fournisseur_rentabilite.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/services/service_tarif_cre.dart';
import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('FournisseurRentabilite', () {
    late FournisseurRentabilite fournisseur;

    setUp(() {
      final service = ServiceTarifCre(
        clientHttp: MockClient((_) async => http.Response('', 503)),
      );
      fournisseur = FournisseurRentabilite(service);
    });

    test('plafonne et arrondit le tarif de rachat du surplus à 4 décimales', () {
      fournisseur.modifierTarifRachatSurplusEur(0.123456);
      expect(fournisseur.tarifReventePersonnalise, isTrue);
      expect(fournisseur.tarifRachatSurplusEur, 0.1235);

      fournisseur.modifierTarifRachatSurplusEur(5.0);
      expect(
        fournisseur.tarifRachatSurplusEur,
        FournisseurRentabilite.tarifRachatSurplusMaxEur,
      );
    });

    test('rétablit le tarif EDF OA par défaut lors de la réinitialisation', () {
      fournisseur.modifierTarifRachatSurplusEur(0.15);
      fournisseur.reinitialiserTarifRachatSurplus();

      expect(fournisseur.tarifReventePersonnalise, isFalse);
      expect(
        fournisseur.tarifRachatSurplusEur,
        ConstantesSolaires.tarifRachatSurplusEurKwh,
      );
    });

    test('borne l’horizon de projection entre 10 et 40 ans', () {
      fournisseur.modifierHorizonProjectionAnnees(5);
      expect(fournisseur.horizonProjectionAnnees, 10);

      fournisseur.modifierHorizonProjectionAnnees(50);
      expect(fournisseur.horizonProjectionAnnees, 40);
    });
  });
}
