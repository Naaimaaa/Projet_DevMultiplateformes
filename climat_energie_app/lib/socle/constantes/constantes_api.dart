class ConstantesApi {
  ConstantesApi._();

  // NASA POWER (Climat & Irradiation solaire)
  static const String urlBaseNasaPower =
      'https://power.larc.nasa.gov/api/temporal/monthly/point';
  static const int anneeDebutNasaPower = 1981;
  static int get anneeFinNasaPower => DateTime.now().year - 1;
  static const Duration dureeValiditeCache = Duration(days: 30);

  // Nominatim / OpenStreetMap (Recherche de lieu & géocodage inverse)
  static const String urlBaseNominatim = 'https://nominatim.openstreetmap.org';
  static const String urlTuilesOsm =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Obligatoire selon la politique d'utilisation d'OpenStreetMap / Nominatim
  static const String userAgentApplication =
      'ClimatEnergieApp';

  // Tarifs réglementés CRE via API tabulaire data.gouv.fr
  static const String idRessourceTarifsCre =
      'c13d05e5-9e55-4d03-bf7e-042a2ade7e49';
  static const String urlBaseTarifsCre =
      'https://tabular-api.data.gouv.fr/api/resources/$idRessourceTarifsCre/data/';

  // NASA FIRMS (Détections de feux de forêt par satellite)
  static const String urlBaseNasaFirms =
      'https://firms.modaps.eosdis.nasa.gov/api/area/csv';
  static const String sourceCapteurFirmsNRT = 'VIIRS_NOAA20_NRT'; // données en temps réels
  static const String sourceCapteurFirmsSP = 'VIIRS_NOAA20_SP'; // données archives
  // url qui permet de savoir pour quelles dates les données NRT et SP sont disponibles
  static const String urlDisponibiliteFirms =
    'https://firms.modaps.eosdis.nasa.gov/api/data_availability/csv';
  static const int joursMaxParRequeteFirms = 5;

  /// Clé optionnelle injectée à la compilation (--dart-define=CLE_FIRMS=...)
  static const String cleFirmsParDefaut =
      String.fromEnvironment('CLE_FIRMS', defaultValue: '');

  // Délai maximal des requêtes réseau
  static const Duration timeoutRequete = Duration(seconds: 15);
}
