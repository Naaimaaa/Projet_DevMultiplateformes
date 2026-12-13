import 'dart:math';
import 'package:http/http.dart' as http;

import '../../../socle/modeles/lieu.dart';
import '../../../socle/constantes/constantes_api.dart';
import '../modeles/disponibilite_firms.dart';
import '../modeles/detection_feu.dart';

class ServiceNasaFirms {
  final http.Client _clientHttp;

  ServiceNasaFirms({http.Client? clientHttp})
      : _clientHttp = clientHttp ?? http.Client(); // permet de faire des requetes http et fournit un client pour les tests
  
  static const double distanceKm = 50;

  String construireRectangle(Lieu lieu) {
    double latitude = lieu.latitude;
    double longitude = lieu.longitude;

    double ecartLatitude = distanceKm / 111.32;

    double latitudeRadians = latitude * pi / 180;
    double ecartLongitude = distanceKm / (111.32 * cos(latitudeRadians));

    double ouest = longitude - ecartLongitude;
    double sud = latitude - ecartLatitude;
    double est = longitude + ecartLongitude;
    double nord = latitude + ecartLatitude;

    return '$ouest,$sud,$est,$nord';
  }

  Future<Map<String, DisponibiliteFirms>> recupererDisponibilites(String cleApi) async {
    final Map<String, DisponibiliteFirms> disponibilites = {};

    // url pour récupérer les disponibilitées de tous les capteurs
    final Uri url = Uri.parse('${ConstantesApi.urlDisponibiliteFirms}/$cleApi/ALL',);

    // récupération des données
    final reponse = await _clientHttp
        .get(url)
        .timeout(const Duration(seconds: 15));

    if (reponse.statusCode != 200) {
      throw Exception('Impossible de récupérer les disponibilités NASA FIRMS.',);
    }

    // découpage du csv à chaque retour de ligne
    final List<String> lignes = reponse.body.trim().split('\n');

    for (int i = 1; i < lignes.length; i++) {
      final List<String> colonnes = lignes[i].trim().split(','); // découpage des colonnes et ajout dans une liste

      final String source = colonnes[0];

      // on récupère uniquement les disponibilitées du capteur NOAA20
      if (source == ConstantesApi.sourceCapteurFirmsNRT || source == ConstantesApi.sourceCapteurFirmsSP) {
        disponibilites[source] = DisponibiliteFirms(dateDebut: DateTime.parse(colonnes[1]), dateFin: DateTime.parse(colonnes[2]));
      }
    }

    if (disponibilites.isEmpty) {
      throw Exception('Aucune source FIRMS disponible.');
    }

    return disponibilites;
  }

  String choisirSource(DateTime date, Map<String, DisponibiliteFirms> disponibilites) {
    final DisponibiliteFirms? sp = disponibilites[ConstantesApi.sourceCapteurFirmsSP]; // données archives
    final DisponibiliteFirms? nrt = disponibilites[ConstantesApi.sourceCapteurFirmsNRT]; // données en temps réel

    // vérification des données SP
    if (sp != null && !date.isBefore(sp.dateDebut) && !date.isAfter(sp.dateFin)) { // !date.isBefore() : supérieur ou égale, !date.isAfter() : inférieure ou égale
      return ConstantesApi.sourceCapteurFirmsSP;
    }

    // vérification des données NRT
    if (nrt != null && !date.isBefore(nrt.dateDebut) && !date.isAfter(nrt.dateFin)) {
      return ConstantesApi.sourceCapteurFirmsNRT;
    }

    throw Exception('Aucune donnée disponible pour cette date.');
  }



}