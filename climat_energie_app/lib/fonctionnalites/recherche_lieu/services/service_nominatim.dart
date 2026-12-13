import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../socle/constantes/constantes_api.dart';
import '../../../socle/modeles/lieu.dart';

class ServiceNominatim {
  ServiceNominatim({http.Client? clientHttp})
    : _clientHttp = clientHttp ?? http.Client();

  final http.Client _clientHttp;
  Future<void> _attenteRequetesPrecedentes = Future<void>.value();
  // Stopwatch mesure le temps écoulé indépendamment de l'heure système.
  Stopwatch? _tempsDepuisDerniereRequete;

  static const Duration _delaiEntreRequetes = Duration(seconds: 1);

  /// En-tête obligatoire selon la politique d'utilisation d'OpenStreetMap Nominatim
  static const Map<String, String> _entetesHttp = {
    'Accept': 'application/json',
    'Accept-Language': 'fr', // Renvoie noms de lieux en français
    'User-Agent': 'ClimatEnergieApp/1.0 (https://github.com/Naaimaaa/Projet_DevMultiplateformes)',
  };

  /// Sérialise les appels et espace leur départ d'au moins une seconde.
  ///
  /// L'enchaînement commun empêche deux opérations concurrentes de passer
  /// ensemble le contrôle de délai, pour la recherche comme le géocodage.
  Future<T> _executerAvecLimiteRequetes<T>(Future<T> Function() requete) async {
    // Ce Completer débloquera l'appel suivant quand cette requête sera terminée.
    final tourSuivant = Completer<void>();
    final tourPrecedent = _attenteRequetesPrecedentes;
    _attenteRequetesPrecedentes = tourSuivant.future;

    await tourPrecedent;
    try {
      final tempsEcoule = _tempsDepuisDerniereRequete?.elapsed;
      if (tempsEcoule != null && tempsEcoule < _delaiEntreRequetes) {
        await Future<void>.delayed(_delaiEntreRequetes - tempsEcoule);
      }

      _tempsDepuisDerniereRequete = Stopwatch()..start();
      return await requete();
    } finally {
      tourSuivant.complete();
    }
  }

  /// Recherche une liste de lieux à partir d'une saisie texte (/search)
  Future<List<Lieu>> rechercherVilles(String requete) async {
    final terme = requete.trim();
    if (terme.length < 2) return [];

    final uri = Uri.parse('${ConstantesApi.urlBaseNominatim}/search').replace(
      queryParameters: {
        'q': terme,
        'format': 'jsonv2',
        'addressdetails': '1', // Pour obtenir un Json détaillé
        'limit': '5', // Limite le nombre de résultats
      },
    );

    final reponse = await _executerAvecLimiteRequetes(
      () => _clientHttp
          .get(uri, headers: _entetesHttp)
          .timeout(ConstantesApi.timeoutRequete),
    );

    if (reponse.statusCode != 200) {
      throw Exception(
        'Erreur serveur Nominatim (code ${reponse.statusCode}).',
      );
    }

    final listeJson = jsonDecode(reponse.body) as List<dynamic>;
    return listeJson
        .map((item) => _convertirJsonEnLieu(item as Map<String, dynamic>))
        .whereType<Lieu>()
        .toList();
  }

  /// Géocodage inverse (/reverse) : retourne un Lieu nommé depuis des coordonnées GPS.
  /// Renvoie null en cas d'échec ou de zone sans commune (ex. pleine mer).
  Future<Lieu?> trouverLieuParCoordonnees(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.parse('${ConstantesApi.urlBaseNominatim}/reverse').replace(
      queryParameters: {
        'lat': latitude.toStringAsFixed(5),
        'lon': longitude.toStringAsFixed(5),
        'format': 'jsonv2',
        'addressdetails': '1', // Pour obtenir un Json détaillé
        'zoom': '18', // Précision maximale
      },
    );

    try {
      final reponse = await _executerAvecLimiteRequetes(
        () => _clientHttp
            .get(uri, headers: _entetesHttp)
            .timeout(ConstantesApi.timeoutRequete),
      );

      if (reponse.statusCode != 200) return null;

      final json = jsonDecode(reponse.body) as Map<String, dynamic>;
      if (json.containsKey('error')) return null;

      return _convertirJsonEnLieu(
        json,
        latitudeForcee: latitude,
        longitudeForcee: longitude,
      );
    } catch (_) {
      return null; // On renvoie null pour permettre à FournisseurLieu de basculer sur 'Ma position' si le géocodage inverse échoue
    }
  }

  Lieu? _convertirJsonEnLieu(
    Map<String, dynamic> json, {
    double? latitudeForcee,
    double? longitudeForcee,
  }) {
    final lat =
        latitudeForcee ?? double.tryParse(json['lat']?.toString() ?? '');
    final lon =
        longitudeForcee ?? double.tryParse(json['lon']?.toString() ?? '');
    if (lat == null || lon == null) return null;

    final adresse = json['address'] as Map<String, dynamic>?;

    // Nominatim classe les localités sous différentes clés selon leur taille
    final commune =
        (adresse?['city'] ??
                adresse?['town'] ??
                adresse?['village'] ??
                adresse?['municipality'] ??
                adresse?['county'] ??
                json['name'])
            ?.toString();

    if (commune == null || commune.isEmpty) {
      return null;
    }

    final rue = adresse?['road']?.toString();
    final numero = adresse?['house_number']?.toString();

    // Construit un libellé précis si une rue/maison est trouvée, sinon garde la commune
    final String nomComplet;
    if (rue != null && rue.isNotEmpty && rue != commune) {
      final prefixeRue = (numero != null && numero.isNotEmpty)
          ? '$numero $rue'
          : rue;
      nomComplet = '$prefixeRue, $commune';
    } else {
      nomComplet = commune;
    }

    final region = adresse?['state'] ?? adresse?['region']?.toString() ?? '';
    final pays = adresse?['country']?.toString() ?? '';

    return Lieu(
      nom: nomComplet,
      region: region,
      pays: pays,
      latitude: lat,
      longitude: lon,
    );
  }
}
