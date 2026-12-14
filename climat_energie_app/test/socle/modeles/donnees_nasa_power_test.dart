import 'package:flutter_test/flutter_test.dart';
import 'package:climat_energie_app/socle/modeles/donnees_nasa_power.dart';

void main() {

  group('ReleveMensuel', () {
    test('Conversion d’un relevé en JSON', () {
      const releve = ReleveMensuel(annee: 2025, mois: 1, temperatureC: 5.2, irradianceKwhM2Jour: 1.8);

      final json = releve.toJson();

      expect(json['annee'], 2025);
      expect(json['mois'], 1);
      expect(json['temperatureC'], 5.2);
      expect(json['irradianceKwhM2Jour'], 1.8);
    });

    test('Création d’un relevé depuis un JSON', () {
      final json = {'annee': 2025, 'mois': 1, 'temperatureC': 5.2, 'irradianceKwhM2Jour': 1.8};

      final releve = ReleveMensuel.fromJson(json);

      expect(releve.annee, 2025);
      expect(releve.mois, 1);
      expect(releve.temperatureC, 5.2);
      expect(releve.irradianceKwhM2Jour, 1.8);
    });
  });


  group('DonneesNasaPower, réponse API', () {
    test('Récupération des valeurs annuelles', () {
      final jsonApi = {
        'properties': {
          'parameter': {
            'T2M': {
              '202413': 12.5,
              '202513': 13.2,
            },
            'ALLSKY_SFC_SW_DWN': {
              '202413': 3.4,
              '202513': 3.6,
            },
          },
        },
      };

      final donnees = DonneesNasaPower.depuisReponseApi(jsonApi: jsonApi, anneeDebut: 2024, anneeFin: 2025);

      expect(donnees.temperaturesAnnuelles, {2024: 12.5, 2025: 13.2});

      expect(donnees.irradiancesAnnuelles, {2024: 3.4, 2025: 3.6});
    });

    test('Récupération des valeurs mensuelles', () {
      final jsonApi = {
        'properties': {
          'parameter': {
            'T2M': {'202501': 5.2},
            'ALLSKY_SFC_SW_DWN': {'202501': 1.8},
          },
        },
      };

      final donnees = DonneesNasaPower.depuisReponseApi(jsonApi: jsonApi, anneeDebut: 2025, anneeFin: 2025);

      expect(donnees.relevesMensuels.length, 1);
      expect(donnees.relevesMensuels[0].annee, 2025);
      expect(donnees.relevesMensuels[0].mois, 1);
      expect(donnees.relevesMensuels[0].temperatureC, 5.2);
      expect(donnees.relevesMensuels[0].irradianceKwhM2Jour, 1.8);
    });

    test('Exception si le champ parameter est absent', () {
      final jsonApi = {'properties': <String, dynamic>{}};
      expect(() => DonneesNasaPower.depuisReponseApi(jsonApi: jsonApi, anneeDebut: 2025, anneeFin: 2025), throwsA(isA<FormatException>()));
    });
  });
}