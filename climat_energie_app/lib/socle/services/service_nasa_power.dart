import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constantes/constantes_api.dart';
import '../modeles/donnees_nasa_power.dart';
import '../modeles/lieu.dart';
import 'service_stockage.dart';

class ServiceNasaPower {
  ServiceNasaPower(
    this._serviceStockage, {
    http.Client? clientHttp, // Permet d'injecter un client HTTP pour les tests unitaires
  }) : _clientHttp = clientHttp ?? http.Client();

  final ServiceStockage _serviceStockage;
  final http.Client _clientHttp;

  Future<ResultatNasaPower> recupererDonnees(
    Lieu lieu, {
    bool forcerRafraichissement = false,
  }) async {
    // Vérification du cache local
    if (!forcerRafraichissement) {
      final enCache = _serviceStockage.lireCacheNasaPower(lieu.cleCache);
      if (enCache != null) {
        return ResultatNasaPower(donnees: enCache, depuisCache: true);
      }
    }

    // Construction de l'URL NASA POWER (/temporal/monthly/point)
    final anneeDebut = ConstantesApi.anneeDebutNasaPower;
    final anneeFin = ConstantesApi.anneeFinNasaPower;

    final uri = Uri.parse(ConstantesApi.urlBaseNasaPower).replace(
      queryParameters: {
        'start': anneeDebut.toString(),
        'end': anneeFin.toString(),
        'latitude': lieu.latitude.toStringAsFixed(4),
        'longitude': lieu.longitude.toStringAsFixed(4),
        'community': 're',
        'parameters': 'T2M,ALLSKY_SFC_SW_DWN',
      },
    );

    // Appel HTTP avec timeout
    final reponse = await _clientHttp
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(ConstantesApi.timeoutRequete);

    if (reponse.statusCode != 200) {
      throw Exception(
        'Erreur serveur NASA POWER (code ${reponse.statusCode}).',
      );
    }

    // Parsing et mise en cache
    final jsonApi = jsonDecode(reponse.body) as Map<String, dynamic>;
    final donnees = DonneesNasaPower.depuisReponseApi(
      jsonApi: jsonApi,
      anneeDebut: anneeDebut,
      anneeFin: anneeFin,
    );

    await _serviceStockage.sauvegarderCacheNasaPower(lieu.cleCache, donnees);

    return ResultatNasaPower(donnees: donnees, depuisCache: false);
  }
}
