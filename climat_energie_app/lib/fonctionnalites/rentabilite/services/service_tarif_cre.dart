import 'dart:async';
import 'dart:convert';

import 'package:climat_energie_app/fonctionnalites/rentabilite/modeles/tarif_cre.dart';
import 'package:climat_energie_app/socle/constantes/constantes_api.dart';
import 'package:http/http.dart' as http;

class ServiceTarifCre {
  ServiceTarifCre({http.Client? clientHttp})
      : _clientHttp = clientHttp ?? http.Client();

  final http.Client _clientHttp;

  /// Récupère le tarif réglementé de vente (Option Base, 6 kVA) via l'API tabulaire
  /// de data.gouv.fr (compatible CORS Web), avec motif explicite si le tarif local
  /// de secours est utilisé.
  Future<TarifCre> recupererTarifBaseEnVigueur() async {
    try {
      final uri = Uri.parse(ConstantesApi.urlBaseTarifsCre).replace(
        queryParameters: const {
          'page_size': '20',
          'DATE_DEBUT__sort': 'desc',
        },
      );

      final reponse = await _clientHttp
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': ConstantesApi.userAgentApplication,
            },
          )
          .timeout(ConstantesApi.timeoutRequete);

      if (reponse.statusCode != 200) {
        return TarifCre.secours(
          raisonRepli: 'Réponse HTTP ${reponse.statusCode}',
        );
      }

      final corps = jsonDecode(reponse.body);
      if (corps is! Map<String, dynamic> || corps['data'] is! List) {
        return TarifCre.secours(
          raisonRepli: 'Réponse inattendue de data.gouv.fr',
        );
      }

      final lignes = (corps['data'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();

      final tarifExtrait = _extraireTarifPlusRecent(lignes);
      return tarifExtrait ??
          TarifCre.secours(
            raisonRepli: 'Aucun tarif valide trouvé dans les données reçues',
          );
    } on TimeoutException {
      return TarifCre.secours(
        raisonRepli: 'Le service data.gouv.fr n’a pas répondu à temps',
      );
    } on http.ClientException {
      return TarifCre.secours(
        raisonRepli: 'Le service data.gouv.fr est momentanément inaccessible',
      );
    } on FormatException {
      return TarifCre.secours(
        raisonRepli: 'La réponse de data.gouv.fr n’a pas pu être lue',
      );
    }
  }

  TarifCre? _extraireTarifPlusRecent(List<Map<String, dynamic>> lignes) {
    if (lignes.isEmpty) return null;

    TarifCre? meilleurTarif;
    DateTime? meilleureDate;

    for (final ligne in lignes) {
      // Filtre sur la puissance souscrite résidentielle standard (6 kVA) si présente
      final puissance = _lireEntier(
        ligne['P_SOUSCRITE'] ??
            ligne['PUISSANCE_SOUSCRITE'] ??
            ligne['PUISSANCE'],
      );
      if (puissance != null && puissance != 6) {
        continue;
      }

      // Extraction du prix variable TTC du kWh
      final prixKwh = _lireDouble(
        ligne['PART_VARIABLE_TTC'] ??
            ligne['PRIX_KWH_TTC'] ??
            ligne['PART_VARIABLE'],
      );

      // Écarte les valeurs aberrantes (ex. en centimes ou nulles)
      if (prixKwh == null || prixKwh <= 0.05 || prixKwh > 2.0) {
        continue;
      }

      final dateBrute = (ligne['DATE_DEBUT'] ??
              ligne['DATE_EFFET'] ??
              ligne['DATE'] ??
              '')
          .toString()
          .trim();
      final dateParsee = _parserDate(dateBrute);

      if (meilleurTarif == null ||
          (dateParsee != null &&
              (meilleureDate == null || dateParsee.isAfter(meilleureDate)))) {
        meilleureDate = dateParsee;
        meilleurTarif = TarifCre(
          prixKwhTtc: prixKwh,
          dateReference:
              dateBrute.isNotEmpty ? dateBrute : 'Tarif CRE en vigueur',
          estDepuisApi: true,
          puissanceSouscriteKva: puissance ?? 6,
        );
      }
    }

    return meilleurTarif;
  }

  double? _lireDouble(dynamic valeur) {
    if (valeur == null) return null;
    if (valeur is num) return valeur.toDouble();
    final nettoye = valeur.toString().trim().replaceAll(',', '.');
    return double.tryParse(nettoye);
  }

  int? _lireEntier(dynamic valeur) {
    if (valeur == null) return null;
    if (valeur is int) return valeur;
    if (valeur is num) return valeur.toInt();
    return int.tryParse(valeur.toString().trim());
  }

  DateTime? _parserDate(String texte) {
    if (texte.isEmpty) return null;
    final iso = DateTime.tryParse(texte);
    if (iso != null) return iso;

    final parties = texte.split('/');
    if (parties.length == 3) {
      final jour = int.tryParse(parties[0]);
      final mois = int.tryParse(parties[1]);
      final annee = int.tryParse(parties[2]);
      if (jour != null && mois != null && annee != null) {
        return DateTime(annee, mois, jour);
      }
    }
    return null;
  }
}
