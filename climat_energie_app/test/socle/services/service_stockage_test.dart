import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_energie_app/socle/modeles/lieu.dart';
import 'package:climat_energie_app/socle/services/service_stockage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ServiceStockage favoris', () {
    test('retourne une liste vide sans favoris enregistrés', () async {
      final preferences = await SharedPreferences.getInstance();
      final stockage = ServiceStockage.avecPreferences(preferences);

      expect(stockage.lireFavoris(), isEmpty);
    });

    test('lit les favoris JSON en les marquant comme favoris', () async {
      SharedPreferences.setMockInitialValues({
        'lieux_favoris': [
          jsonEncode({
            'nom': 'Orléans',
            'region': 'Centre-Val de Loire',
            'pays': 'France',
            'latitude': 47.9029,
            'longitude': 1.9093,
            'estFavori': false,
          }),
        ],
      });
      final preferences = await SharedPreferences.getInstance();
      final stockage = ServiceStockage.avecPreferences(preferences);

      final favoris = stockage.lireFavoris();

      expect(favoris, hasLength(1));
      expect(favoris.single.nom, 'Orléans');
      expect(favoris.single.estFavori, isTrue);
    });

    test('sauvegarde et relit les lieux favoris', () async {
      final preferences = await SharedPreferences.getInstance();
      final stockage = ServiceStockage.avecPreferences(preferences);
      const lieu = Lieu(
        nom: 'Lyon',
        region: 'Auvergne-Rhône-Alpes',
        pays: 'France',
        latitude: 45.764,
        longitude: 4.8357,
      );

      await stockage.sauvegarderFavoris([lieu]);

      final favoris = stockage.lireFavoris();
      expect(favoris, hasLength(1));
      expect(favoris.single.nom, 'Lyon');
      expect(favoris.single.estFavori, isTrue);
    });
  });
}
