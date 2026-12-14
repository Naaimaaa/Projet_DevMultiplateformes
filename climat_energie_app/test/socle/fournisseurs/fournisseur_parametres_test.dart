import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:climat_energie_app/socle/services/service_stockage.dart';
import 'package:climat_energie_app/socle/fournisseurs/fournisseur_parametres.dart';

void main() {
  late ServiceStockage serviceStockage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    serviceStockage = await ServiceStockage.creer();
  });

  group('FournisseurParametres', () {
    test('Récupération de la clé enregistrée', () async {
      await serviceStockage.sauvegarderCleFirms('cle123');

      final fournisseur = FournisseurParametres(serviceStockage);

      expect(fournisseur.cleApiFirms, 'cle123');
      expect(fournisseur.aUneCleFirms, true);
    });

    test('Modification de la clé API', () async {
      final fournisseur = FournisseurParametres(serviceStockage);

      await fournisseur.mettreAJourCleFirms('nouvelleCle');

      expect(fournisseur.cleApiFirms, 'nouvelleCle');
      expect(fournisseur.aUneCleFirms, true);
      expect(serviceStockage.lireCleFirms(), 'nouvelleCle');
    });

    test('Suppression des espaces autour de la clé', () async {
      final fournisseur = FournisseurParametres(serviceStockage);

      await fournisseur.mettreAJourCleFirms('  cle123  ');

      expect(fournisseur.cleApiFirms, 'cle123');
      expect(serviceStockage.lireCleFirms(), 'cle123');
    });

    test('Aucune clé enregistrée', () {
      final fournisseur = FournisseurParametres(serviceStockage);

      expect(fournisseur.cleApiFirms, '');
      expect(fournisseur.aUneCleFirms, false);
    });
  });
}