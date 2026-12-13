import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_energie_app/socle/fournisseurs/fournisseur_lieu.dart';
import 'package:climat_energie_app/socle/modeles/lieu.dart';
import 'package:climat_energie_app/socle/services/service_localisation.dart';
import 'package:climat_energie_app/socle/services/service_stockage.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('FournisseurLieu favoris', () {
    test('ajoute et retire le lieu actif après sauvegarde', () async {
      final preferences = await SharedPreferences.getInstance();
      final stockage = ServiceStockage.avecPreferences(preferences);
      const lieuInitial = Lieu(
        nom: 'Orléans',
        latitude: 47.9029,
        longitude: 1.9093,
      );
      final fournisseur = FournisseurLieu(
        stockage,
        ServiceLocalisation(),
        lieuInitial: lieuInitial,
      );
      addTearDown(fournisseur.dispose);

      await fournisseur.basculerFavori();
      expect(fournisseur.estLieuActuelFavori, isTrue);
      expect(fournisseur.lieuActuel.estFavori, isTrue);
      expect(stockage.lireFavoris(), hasLength(1));

      await fournisseur.basculerFavori();
      expect(fournisseur.estLieuActuelFavori, isFalse);
      expect(fournisseur.lieuActuel.estFavori, isFalse);
      expect(stockage.lireFavoris(), isEmpty);
    });

    test(
      'préserve les deux lieux ajoutés par des actions concurrentes',
      () async {
        final preferences = await SharedPreferences.getInstance();
        final stockage = ServiceStockage.avecPreferences(preferences);
        final fournisseur = FournisseurLieu(
          stockage,
          ServiceLocalisation(),
          lieuInitial: const Lieu(
            nom: 'Orléans',
            latitude: 47.9029,
            longitude: 1.9093,
          ),
        );
        addTearDown(fournisseur.dispose);
        const premierLieu = Lieu(
          nom: 'Lyon',
          latitude: 45.764,
          longitude: 4.8357,
        );
        const secondLieu = Lieu(
          nom: 'Rennes',
          latitude: 48.1173,
          longitude: -1.6778,
        );

        await Future.wait([
          fournisseur.basculerFavori(premierLieu),
          fournisseur.basculerFavori(secondLieu),
        ]);

        expect(fournisseur.favoris.map((lieu) => lieu.cleCache).toSet(), {
          premierLieu.cleCache,
          secondLieu.cleCache,
        });
        expect(stockage.lireFavoris().map((lieu) => lieu.cleCache).toSet(), {
          premierLieu.cleCache,
          secondLieu.cleCache,
        });
      },
    );
  });
}
