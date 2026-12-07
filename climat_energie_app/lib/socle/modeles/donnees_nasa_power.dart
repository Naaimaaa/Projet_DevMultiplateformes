/// Classe pour représenter un mois X pour une année Y
class ReleveMensuel {
  const ReleveMensuel({
    required this.annee,
    required this.mois,
    required this.temperatureC,
    required this.irradianceKwhM2Jour,
  });

  final int annee;
  final int mois; // 1 à 12
  final double temperatureC;
  final double irradianceKwhM2Jour;

  Map<String, dynamic> toJson() => {
        'annee': annee,
        'mois': mois,
        'temperatureC': temperatureC,
        'irradianceKwhM2Jour': irradianceKwhM2Jour,
      };

  factory ReleveMensuel.fromJson(Map<String, dynamic> json) => ReleveMensuel(
        annee: json['annee'] as int,
        mois: json['mois'] as int,
        temperatureC: (json['temperatureC'] as num).toDouble(),
        irradianceKwhM2Jour: (json['irradianceKwhM2Jour'] as num).toDouble(),
      );
}

class DonneesNasaPower {
  const DonneesNasaPower({
    required this.anneeDebut,
    required this.anneeFin,
    required this.dateRecuperation, // Permet de savoir si la donnée est récente ou non (utile pour le cache)
    required this.temperaturesAnnuelles,
    required this.irradiancesAnnuelles,
    required this.relevesMensuels,
  });

  final int anneeDebut;
  final int anneeFin;
  final DateTime dateRecuperation;

  /// Clé = année (ex: 2025), Valeur = température moyenne annuelle (°C)
  final Map<int, double> temperaturesAnnuelles;

  /// Clé = année (ex: 2025), Valeur = irradiance moyenne annuelle (kWh/m²/jour)
  final Map<int, double> irradiancesAnnuelles;

  /// Détail mois par mois (utile pour le graphique de production solaire mensuelle)
  final List<ReleveMensuel> relevesMensuels;

  /// Parse directement la réponse JSON brute de l'API NASA POWER (/temporal/monthly/point)
  factory DonneesNasaPower.depuisReponseApi({
    required Map<String, dynamic> jsonApi,
    required int anneeDebut,
    required int anneeFin,
    DateTime? dateRecuperation,
  }) {
    final properties = jsonApi['properties'] as Map<String, dynamic>?;
    final parameter = properties?['parameter'] as Map<String, dynamic>?;

    if (parameter == null) {
      throw const FormatException('Réponse NASA POWER invalide : champ parameter absent.');
    }

    final brutT2m = (parameter['T2M'] as Map<String, dynamic>?) ?? {}; // Température moyenne à 2m (°C)
    final brutIrr = (parameter['ALLSKY_SFC_SW_DWN'] as Map<String, dynamic>?) ?? {}; // Irradiance totale à la surface (kWh/m²/jour)

    final temperaturesAnnuelles = <int, double>{};
    final irradiancesAnnuelles = <int, double>{};
    final relevesMensuels = <ReleveMensuel>[];

    for (int annee = anneeDebut; annee <= anneeFin; annee++) {
      // Clé "13" = moyenne annuelle calculée par NASA POWER
      final cleAnnuelle = '${annee}13';
      final tAnnuelle = (brutT2m[cleAnnuelle] as num?)?.toDouble();
      final iAnnuelle = (brutIrr[cleAnnuelle] as num?)?.toDouble();

      // On ne garde que les valeurs valides (NASA POWER renvoie -999 pour les années sans données)
      if (tAnnuelle != null && tAnnuelle > -900) {
        temperaturesAnnuelles[annee] = tAnnuelle;
      }
      if (iAnnuelle != null && iAnnuelle > -900) {
        irradiancesAnnuelles[annee] = iAnnuelle;
      }

      // Clés "01" à "12" = moyennes mensuelles
      for (int mois = 1; mois <= 12; mois++) {
        final cleMois = '$annee${mois.toString().padLeft(2, '0')}'; // padLeft permet d'ajouter un zéro si besoin (ex: 1 devient 01)
        final tMois = (brutT2m[cleMois] as num?)?.toDouble();
        final iMois = (brutIrr[cleMois] as num?)?.toDouble();

        // On ne garde que les valeurs valides (NASA POWER renvoie -999 pour les mois sans données)
        if (tMois != null && tMois > -900 && iMois != null && iMois > -900) {
          relevesMensuels.add(
            ReleveMensuel(
              annee: annee,
              mois: mois,
              temperatureC: tMois,
              irradianceKwhM2Jour: iMois,
            ),
          );
        }
      }
    }

    return DonneesNasaPower(
      anneeDebut: anneeDebut,
      anneeFin: anneeFin,
      dateRecuperation: dateRecuperation ?? DateTime.now(),
      temperaturesAnnuelles: temperaturesAnnuelles,
      irradiancesAnnuelles: irradiancesAnnuelles,
      relevesMensuels: relevesMensuels,
    );
  }

  /// Sérialisation pour le stockage local (cache SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'anneeDebut': anneeDebut,
      'anneeFin': anneeFin,
      'dateRecuperation': dateRecuperation.toIso8601String(),
      'temperaturesAnnuelles': temperaturesAnnuelles.map(
        (annee, val) => MapEntry(annee.toString(), val),
      ),
      'irradiancesAnnuelles': irradiancesAnnuelles.map(
        (annee, val) => MapEntry(annee.toString(), val),
      ),
      'relevesMensuels': relevesMensuels.map((r) => r.toJson()).toList(),
    };
  }

  factory DonneesNasaPower.fromJson(Map<String, dynamic> json) {
    final mapTemp = (json['temperaturesAnnuelles'] as Map<String, dynamic>)
        .map((k, v) => MapEntry(int.parse(k), (v as num).toDouble()));

    final mapIrr = (json['irradiancesAnnuelles'] as Map<String, dynamic>)
        .map((k, v) => MapEntry(int.parse(k), (v as num).toDouble()));

    final listeMensuelle = (json['relevesMensuels'] as List<dynamic>)
        .map((e) => ReleveMensuel.fromJson(e as Map<String, dynamic>))
        .toList();

    return DonneesNasaPower(
      anneeDebut: json['anneeDebut'] as int,
      anneeFin: json['anneeFin'] as int,
      dateRecuperation: DateTime.parse(json['dateRecuperation'] as String),
      temperaturesAnnuelles: mapTemp,
      irradiancesAnnuelles: mapIrr,
      relevesMensuels: listeMensuelle,
    );
  }
}

/// Enveloppe retournée par ServiceNasaPower pour savoir si la donnée vient du cache
/// Cela permet de savoir si on affiche un message indiquant la récupération des données depuis le cache ou non
class ResultatNasaPower {
  const ResultatNasaPower({
    required this.donnees,
    required this.depuisCache,
  });

  final DonneesNasaPower donnees;
  final bool depuisCache;
}
