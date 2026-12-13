import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constantes/constantes_api.dart';
import '../modeles/donnees_nasa_power.dart';
import '../modeles/lieu.dart';

/// wrapper autour de SharedPreferences pour gérer le stockage local des données de l'application
class ServiceStockage {
  ServiceStockage._(this._prefs);

  /// Constructeur utile pour les tests unitaires (injection d'une instance mockée)
  ServiceStockage.avecPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const String _cleApiFirms = 'cle_api_firms';
  static const String _cleFavoris = 'lieux_favoris';
  static const String _prefixeCacheNasa = 'cache_nasa_'; // Utile pour éviter des collisions de nom, repérer les clés de cache NASA POWER dans le stockage local.

  static Future<ServiceStockage> creer() async {
    final prefs = await SharedPreferences.getInstance();
    return ServiceStockage._(prefs);
  }

  // Clé API NASA FIRMS

  /// Lit la clé API FIRMS depuis le stockage local.
  /// Si aucune clé n'est trouvée, retourne la clé par défaut.
  String lireCleFirms() {
    final cleEnregistree = _prefs.getString(_cleApiFirms);
    if (cleEnregistree != null && cleEnregistree.trim().isNotEmpty) {
      return cleEnregistree.trim();
    }
    return ConstantesApi.cleFirmsParDefaut;
  }

  Future<void> sauvegarderCleFirms(String cle) async {
    await _prefs.setString(_cleApiFirms, cle.trim());
  }

  // Lieux favoris

  List<Lieu> lireFavoris() {
    final listeJson = _prefs.getStringList(_cleFavoris) ?? [];
    return listeJson.map((chaine) {
      final map = jsonDecode(chaine) as Map<String, dynamic>;
      return Lieu.fromJson(map).copierAvec(estFavori: true);
    }).toList();
  }

  Future<void> sauvegarderFavoris(List<Lieu> favoris) async {
    final listeJson = favoris
        .map((lieu) => jsonEncode(lieu.copierAvec(estFavori: true).toJson()))
        .toList();
    final sauvegardeReussie = await _prefs.setStringList(
      _cleFavoris,
      listeJson,
    );
    if (!sauvegardeReussie) {
      throw Exception('Impossible d’enregistrer les favoris. Réessayez.');
    }
  }

  // Cache NASA POWER

  DonneesNasaPower? lireCacheNasaPower(String cleCacheLieu) {
    final brut = _prefs.getString('$_prefixeCacheNasa$cleCacheLieu');
    if (brut == null) return null;

    try {
      final map = jsonDecode(brut) as Map<String, dynamic>;
      final donnees = DonneesNasaPower.fromJson(map);

      // Vérifie si le cache est encore valide (< 30 jours)
      final ageCache = DateTime.now().difference(donnees.dateRecuperation);
      if (ageCache > ConstantesApi.dureeValiditeCache) {
        return null;
      }
      return donnees;
    } catch (_) {
      return null;
    }
  }

  Future<void> sauvegarderCacheNasaPower(
    String cleCacheLieu,
    DonneesNasaPower donnees,
  ) async {
    final chaineJson = jsonEncode(donnees.toJson());
    await _prefs.setString('$_prefixeCacheNasa$cleCacheLieu', chaineJson);
  }
}
