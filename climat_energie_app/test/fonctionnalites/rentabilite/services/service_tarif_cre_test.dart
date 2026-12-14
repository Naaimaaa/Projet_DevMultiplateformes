import 'package:climat_energie_app/fonctionnalites/rentabilite/services/service_tarif_cre.dart';
import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ServiceTarifCre', () {
    test('retourne le tarif valide fourni par l’API', () async {
      final service = ServiceTarifCre(
        clientHttp: MockClient(
          (_) async => http.Response(
            '{"data":[{"P_SOUSCRITE":6,"PART_VARIABLE_TTC":0.2516,"DATE_DEBUT":"2025-02-01"}]}',
            200,
          ),
        ),
      );

      final tarif = await service.recupererTarifBaseEnVigueur();

      expect(tarif.estDepuisApi, isTrue);
      expect(tarif.prixKwhTtc, 0.2516);
      expect(tarif.dateReference, '2025-02-01');
      expect(tarif.raisonRepli, isNull);
    });

    test(
      'explique le recours au tarif de secours si l’API répond en erreur',
      () async {
        final service = ServiceTarifCre(
          clientHttp: MockClient((_) async => http.Response('', 503)),
        );

        final tarif = await service.recupererTarifBaseEnVigueur();

        expect(tarif.estDepuisApi, isFalse);
        expect(tarif.prixKwhTtc, ConstantesSolaires.tarifAchatCreSecoursEurKwh);
        expect(tarif.raisonRepli, 'Réponse HTTP 503');
      },
    );

    test(
      'explique le recours au tarif de secours si la réponse JSON est invalide',
      () async {
        final service = ServiceTarifCre(
          clientHttp: MockClient((_) async => http.Response('{', 200)),
        );

        final tarif = await service.recupererTarifBaseEnVigueur();

        expect(tarif.estDepuisApi, isFalse);
        expect(
          tarif.raisonRepli,
          'La réponse de data.gouv.fr n’a pas pu être lue',
        );
      },
    );

    test(
      'explique le recours au tarif de secours si aucune ligne valide existe',
      () async {
        final service = ServiceTarifCre(
          clientHttp: MockClient(
            (_) async => http.Response('{"data":[]}', 200),
          ),
        );

        final tarif = await service.recupererTarifBaseEnVigueur();

        expect(tarif.estDepuisApi, isFalse);
        expect(
          tarif.raisonRepli,
          'Aucun tarif valide trouvé dans les données reçues',
        );
      },
    );

    test(
      'explique le recours au tarif de secours en cas d’erreur réseau',
      () async {
        final service = ServiceTarifCre(
          clientHttp: MockClient(
            (_) async => throw http.ClientException('Connexion interrompue'),
          ),
        );

        final tarif = await service.recupererTarifBaseEnVigueur();

        expect(tarif.estDepuisApi, isFalse);
        expect(
          tarif.raisonRepli,
          'Le service data.gouv.fr est momentanément inaccessible',
        );
      },
    );

    test('laisse remonter les erreurs inattendues au lieu de les masquer', () {
      final service = ServiceTarifCre(
        clientHttp: MockClient((_) async => throw StateError('erreur interne')),
      );

      expect(service.recupererTarifBaseEnVigueur(), throwsA(isA<StateError>()));
    });
  });
}
