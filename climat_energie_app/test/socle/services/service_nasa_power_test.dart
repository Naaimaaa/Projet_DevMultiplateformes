import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_energie_app/socle/constantes/constantes_api.dart';
import 'package:climat_energie_app/socle/modeles/lieu.dart';
import 'package:climat_energie_app/socle/services/service_stockage.dart';
import 'package:climat_energie_app/socle/services/service_nasa_power.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ServiceStockage serviceStockage;

  const lieu = Lieu(nom: 'Orléans', pays: 'France', latitude: 47.9029, longitude: 1.9093);

  final annee = ConstantesApi.anneeFinNasaPower;

  final jsonApi = {
    'properties': {
      'parameter': {
        'T2M': {'${annee}13': 12.5},
        'ALLSKY_SFC_SW_DWN': {'${annee}13': 3.4},
      },
    },
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});  // simule un stockage local vide
    serviceStockage = await ServiceStockage.creer();
  });

  test('Récupération des données depuis API', () async {
    final client = MockClient((requete) async {
      return http.Response(jsonEncode(jsonApi), 200);
    });

    final service = ServiceNasaPower(serviceStockage, clientHttp: client);

    final resultat = await service.recupererDonnees(lieu);

    expect(resultat.depuisCache, false);
    expect(resultat.donnees.temperaturesAnnuelles[annee], 12.5);
    expect(resultat.donnees.irradiancesAnnuelles[annee], 3.4);

    expect(serviceStockage.lireCacheNasaPower(lieu.cleCache), isNotNull);
  });

  test('Récupération des données depuis le cache', () async {
    final client = MockClient((requete) async {
      return http.Response(jsonEncode(jsonApi), 200);
    });

    final service = ServiceNasaPower(serviceStockage, clientHttp: client);

    final resultat1 = await service.recupererDonnees(lieu);
    final resultat2 = await service.recupererDonnees(lieu);

    expect(resultat1.depuisCache, false);
    expect(resultat2.depuisCache, true);
  });

  test('Rafraîchissement forcé des données', () async {
    final client = MockClient((requete) async {
      return http.Response(jsonEncode(jsonApi), 200);
    });

    final service = ServiceNasaPower(serviceStockage, clientHttp: client);

    await service.recupererDonnees(lieu);

    final resultat = await service.recupererDonnees(lieu, forcerRafraichissement: true);

    expect(resultat.depuisCache, false);
  });

  test('Exception en cas erreur', () async {
    final client = MockClient((requete) async {
      return http.Response('Erreur', 500);
    });

    final service = ServiceNasaPower(serviceStockage, clientHttp: client);

    await expectLater(service.recupererDonnees(lieu), throwsA(isA<Exception>()),);
  });
}