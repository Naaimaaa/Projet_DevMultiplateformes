import 'package:flutter_test/flutter_test.dart';

import 'package:climat_energie_app/socle/modeles/lieu.dart';

void main() {
  group('Lieu', () {
    test('formate correctement les coordonnées sud et ouest', () {
      const lieu = Lieu(
        nom: 'Lieu test',
        latitude: -12.34567,
        longitude: -98.76543,
      );

      expect(lieu.coordonneesFormatees, '12.3457° S, 98.7654° W');
    });

    test('utilise une clé normalisée à quatre décimales pour son identité', () {
      const premierLieu = Lieu(
        nom: 'Premier nom',
        latitude: 47.90291,
        longitude: 1.90931,
      );
      const memePosition = Lieu(
        nom: 'Autre nom',
        latitude: 47.90294,
        longitude: 1.90934,
      );

      expect(premierLieu.cleCache, '47.9029_1.9093');
      expect(premierLieu, memePosition);
      expect(premierLieu.hashCode, memePosition.hashCode);
    });
  });
}
