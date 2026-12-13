import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:climat_energie_app/fonctionnalites/recherche_lieu/services/service_nominatim.dart';

void main() {
  group('ServiceNominatim.rechercherVilles', () {
    test('envoie une recherche et convertit la réponse en lieux', () async {
      http.Request? requeteRecue;
      final client = MockClient((requete) async {
        requeteRecue = requete;
        return http.Response(
          jsonEncode([
            {
              'lat': '47.9029',
              'lon': '1.9093',
              'address': {
                'city': 'Orléans',
                'state': 'Centre-Val de Loire',
                'country': 'France',
                'road': 'Rue Royale',
                'house_number': '12',
              },
            },
          ]),
          200,
        );
      });

      final lieux = await ServiceNominatim(clientHttp: client)
          .rechercherVilles('  Orléans  ');

      final requete = requeteRecue!;
      expect(requete.method, 'GET');
      expect(requete.url.path, '/search');
      expect(requete.url.queryParameters['q'], 'Orléans');
      expect(requete.url.queryParameters['format'], 'jsonv2');
      expect(requete.url.queryParameters['addressdetails'], '1');
      expect(requete.url.queryParameters['limit'], '5');
      expect(requete.headers['Accept-Language'], 'fr');
      expect(requete.headers['User-Agent'], isNotEmpty);
      expect(lieux, hasLength(1));
      expect(lieux.single.nom, '12 Rue Royale, Orléans');
      expect(lieux.single.region, 'Centre-Val de Loire');
      expect(lieux.single.pays, 'France');
      expect(lieux.single.latitude, 47.9029);
      expect(lieux.single.longitude, 1.9093);
    });

    test('ne contacte pas le service pour une requête trop courte', () async {
      var nombreAppels = 0;
      final client = MockClient((_) async {
        nombreAppels++;
        return http.Response('[]', 200);
      });

      final lieux = await ServiceNominatim(clientHttp: client)
          .rechercherVilles(' a ');

      expect(lieux, isEmpty);
      expect(nombreAppels, 0);
    });

    test('signale une réponse de recherche non réussie', () async {
      final client = MockClient(
        (_) async => http.Response('Service indisponible', 503),
      );

      await expectLater(
        ServiceNominatim(clientHttp: client).rechercherVilles('Paris'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('ServiceNominatim.trouverLieuParCoordonnees', () {
    test(
      'envoie les coordonnées arrondies et lit le géocodage inverse',
      () async {
        http.Request? requeteRecue;
        final client = MockClient((requete) async {
          requeteRecue = requete;
          return http.Response(
            jsonEncode({
              'address': {
                'town': 'Rennes',
                'region': 'Bretagne',
                'country': 'France',
              },
            }),
            200,
          );
        });
        const latitude = 48.123456;
        const longitude = -1.234567;

        final lieu = await ServiceNominatim(clientHttp: client)
            .trouverLieuParCoordonnees(latitude, longitude);

        final requete = requeteRecue!;
        expect(requete.method, 'GET');
        expect(requete.url.path, '/reverse');
        expect(requete.url.queryParameters['lat'], '48.12346');
        expect(requete.url.queryParameters['lon'], '-1.23457');
        expect(requete.url.queryParameters['format'], 'jsonv2');
        expect(requete.url.queryParameters['zoom'], '18');
        expect(lieu?.nom, 'Rennes');
        expect(lieu?.region, 'Bretagne');
        expect(lieu?.pays, 'France');
        expect(lieu?.latitude, latitude);
        expect(lieu?.longitude, longitude);
      },
    );

    test('retourne null si le service ne trouve pas de lieu', () async {
      final client = MockClient(
        (_) async => http.Response('Service indisponible', 503),
      );

      final lieu = await ServiceNominatim(clientHttp: client)
          .trouverLieuParCoordonnees(48.1, -1.2);

      expect(lieu, isNull);
    });
  });
}
