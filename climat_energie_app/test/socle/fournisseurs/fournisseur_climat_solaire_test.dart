import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_energie_app/socle/constantes/constantes_api.dart';
import 'package:climat_energie_app/socle/modeles/lieu.dart';
import 'package:climat_energie_app/socle/services/service_stockage.dart';
import 'package:climat_energie_app/socle/services/service_nasa_power.dart';
import 'package:climat_energie_app/socle/fournisseurs/fournisseur_climat_solaire.dart';

void main() {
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
    SharedPreferences.setMockInitialValues({});
    serviceStockage = await ServiceStockage.creer();
  });

  test('Chargement des données pour un lieu', () async {
    final client = MockClient((requete) async {
      return http.Response(jsonEncode(jsonApi), 200);
    });

    final service = ServiceNasaPower(serviceStockage, clientHttp: client);
    final fournisseur = FournisseurClimatSolaire(service);

    await fournisseur.chargerPourLieu(lieu);

    expect(fournisseur.lieuCharge, lieu);
    expect(fournisseur.aDesDonnees, true);
    expect(fournisseur.donnees!.temperaturesAnnuelles[annee], 12.5);
    expect(fournisseur.depuisCache, false);
    expect(fournisseur.chargementEnCours, false);
    expect(fournisseur.erreur, isNull);
  });

  test('Chargement des données depuis le cache', () async {
    final client = MockClient((requete) async {
      return http.Response(jsonEncode(jsonApi), 200);
    });

    final service = ServiceNasaPower(serviceStockage, clientHttp: client);

    await service.recupererDonnees(lieu);

    final fournisseur = FournisseurClimatSolaire(service);

    await fournisseur.chargerPourLieu(lieu);

    expect(fournisseur.depuisCache, true);
    expect(fournisseur.aDesDonnees, true);
    expect(fournisseur.chargementEnCours, false);
  });

  test('Pas de rechargement pour le même lieu', () async {
    final client = MockClient((requete) async {
      return http.Response(jsonEncode(jsonApi), 200);
    });

    final service = ServiceNasaPower(serviceStockage, clientHttp: client);
    final fournisseur = FournisseurClimatSolaire(service);

    await fournisseur.chargerPourLieu(lieu);

    final anciennesDonnees = fournisseur.donnees;

    await fournisseur.chargerPourLieu(lieu);

    expect(identical(fournisseur.donnees, anciennesDonnees), true);
    expect(fournisseur.depuisCache, false);
  });

  test('Gestion d’une erreur serveur', () async {
    final client = MockClient((requete) async {
      return http.Response('Erreur serveur', 500);
    });

    final service = ServiceNasaPower(serviceStockage, clientHttp: client);
    final fournisseur = FournisseurClimatSolaire(service);

    await fournisseur.chargerPourLieu(lieu);

    expect(fournisseur.erreur, isNotNull);
    expect(fournisseur.chargementEnCours, false);
    expect(fournisseur.aDesDonnees, false);
  });
}