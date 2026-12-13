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

  /// calcule les limites du rectangle géographique à 50 km autour du lieu
  /// retourne les coordonnées sous la forme ouest,sud,est,nord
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

  /// interroge l'API NASA FIRMS pour récupérer les périodes de disponibilité des données NRT et SP du capteur NOAA-20
  /// retourne une Map associant chaque source (capteur NRT ou capteur SP) à ses dates de disponibilité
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

  /// détermine la source à utiliser pour une date donnée en fonction des disponibilités
  /// retourne le nom de la source (NRT ou SP)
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

  /// récupère les détections autour du lieu pendant la période demandée
  /// et découpe la période en plusieurs requêtes selon le nombre maximal de jours autorisés
  /// retourne la liste de toutes les détections récupérées
  Future<List<DetectionFeu>> recupererDetections(Lieu lieu, DateTime dateDebut, DateTime dateFin, String cleApi) async {
    final List<DetectionFeu> detections = [];

    final String rectangle = construireRectangle(lieu);

    final Map<String, DisponibiliteFirms> disponibilites = await recupererDisponibilites(cleApi);

    DateTime dateCourante = DateTime(dateDebut.year, dateDebut.month, dateDebut.day);

    while (!dateCourante.isAfter(dateFin)) {
      final String source = choisirSource(dateCourante, disponibilites);

      int nbJours = 1;

      DateTime dateSuivante = DateTime(dateCourante.year, dateCourante.month, dateCourante.day + 1);

      // construction d'un bloc de jours utilisant la même source
      while (nbJours < ConstantesApi.joursMaxParRequeteFirms && !dateSuivante.isAfter(dateFin) && choisirSource(dateSuivante, disponibilites) == source) {
        nbJours++;

        dateSuivante = DateTime(dateSuivante.year, dateSuivante.month, dateSuivante.day + 1); // dart gère les changements de mois et années
      }

      final String dateFormatee = dateCourante.toIso8601String().substring(0, 10); // transformation vers le format attendu par l'API

      final Uri url = Uri.parse('${ConstantesApi.urlBaseNasaFirms}/$cleApi/$source/$rectangle/$nbJours/$dateFormatee');

      final reponse = await _clientHttp
          .get(url)
          .timeout(const Duration(seconds: 15));

      if (reponse.statusCode != 200) {
        throw Exception('Impossible de récupérer les détections.');
      }

      // regroupement des resultats
      detections.addAll(lireCsvDetections(reponse.body));

      dateCourante = dateSuivante;
    }
    return detections;
  }

  /// transforme les données CSV retournées par NASA FIRMS en objets DetectionFeu
  /// retourne la liste des détections
  List<DetectionFeu> lireCsvDetections(String csv) {
    final List<DetectionFeu> detections = [];

    // découpage du csv à chaque retour de ligne
    final List<String> lignes = csv.trim().split('\n');

    final List<String> entete = lignes[0].trim().split(',');

    // indices des colonnes
    final int indiceLatitude = entete.indexOf('latitude');
    final int indiceLongitude = entete.indexOf('longitude');
    final int indiceDate = entete.indexOf('acq_date');
    final int indiceFrp = entete.indexOf('frp');

    for (int i = 1; i < lignes.length; i++) {
      final List<String> colonnes = lignes[i].trim().split(',');

      // création de l'objet DetectinFeu et ajout dans la liste
      detections.add(
        DetectionFeu(
          latitude: double.parse(colonnes[indiceLatitude]),
          longitude: double.parse(colonnes[indiceLongitude]),
          date: DateTime.parse(colonnes[indiceDate]),
          frp: double.tryParse(colonnes[indiceFrp]),
        ),
      );
    }

  return detections;
}

}