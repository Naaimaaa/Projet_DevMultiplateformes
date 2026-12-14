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
}