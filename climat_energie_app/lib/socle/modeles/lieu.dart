class Lieu {
  const Lieu({
    required this.nom,
    required this.latitude,
    required this.longitude,
    this.region = '',
    this.pays = '',
    this.estFavori = false,
  });

  final String nom;
  final double latitude;
  final double longitude;
  final String region;
  final String pays;
  final bool estFavori;

  /// Renvoie un libellé court
  /// Exemple : 'Orléans, France'
  String get libelleCourt => pays.isNotEmpty ? '$nom, $pays' : nom;

  /// Renvoie un sous-titre pour l'affichage
  /// Exemple : 'Centre-Val de Loire, France'
  String get sousTitre {
    if (region.isNotEmpty && pays.isNotEmpty) return '$region, $pays';
    if (region.isNotEmpty) return region;
    return pays;
  }

  /// Renvoie les coordonnées formatées
  /// Exemple : '48.4472° N, 1.4894° W'
  String get coordonneesFormatees {
    final directionLatitude = latitude >= 0 ? 'N' : 'S';
    final directionLongitude = longitude >= 0 ? 'E' : 'W';
    return '${latitude.abs().toStringAsFixed(4)}° $directionLatitude, ' // toStringAsFixed pour définir le nombre de décimales à 4
        '${longitude.abs().toStringAsFixed(4)}° $directionLongitude';
  }

/// Renvoie une copie de l'objet avec des valeurs modifiées
/// Cela est utile par exemple pour "modifier" un lieu en le mettant favori
Lieu copierAvec({
    String? nom,
    String? region,
    String? pays,
    double? latitude,
    double? longitude,
    bool? estFavori,
  }) {
    return Lieu(
      nom: nom ?? this.nom,
      region: region ?? this.region,
      pays: pays ?? this.pays,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      estFavori: estFavori ?? this.estFavori,
    );
  }

  /// Convertit l'objet en JSON (utile pour SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'region': region,
      'pays': pays,
      'latitude': latitude,
      'longitude': longitude,
      'estFavori': estFavori,
    };
  }

  /// Crée un objet Lieu à partir d'un JSON (utile pour SharedPreferences)
  factory Lieu.fromJson(Map<String, dynamic> json) {
    return Lieu(
      nom: json['nom'] as String? ?? 'Lieu inconnu',
      region: json['region'] as String? ?? '',
      pays: json['pays'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      estFavori: json['estFavori'] as bool? ?? false,
    );
  }

  /// Clé unique normalisée pour le cache SharedPreferences (ex: "47.9029_1.9093")
  String get cleCache =>
    '${latitude.toStringAsFixed(4)}_${longitude.toStringAsFixed(4)}';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Lieu && other.cleCache == cleCache;
  }

  @override
  int get hashCode => cleCache.hashCode;

}
