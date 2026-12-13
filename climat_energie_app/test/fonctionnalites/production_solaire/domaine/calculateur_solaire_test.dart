import 'package:climat_energie_app/fonctionnalites/production_solaire/domaine/calculateur_solaire.dart';
import 'package:climat_energie_app/fonctionnalites/production_solaire/modeles/installation_solaire.dart';
import 'package:climat_energie_app/socle/modeles/donnees_nasa_power.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculateurSolaire - Conversions surface <-> puissance', () {
    late double rendementStandard;

    setUp(() {
      rendementStandard = 0.20;
    });

    tearDown(() {
      rendementStandard = 0.0;
    });

    test('convertit correctement la surface en puissance crête', () {
      expect(
        CalculateurSolaire.surfaceVersPuissanceKwc(
          15.0,
          rendementPanneau: rendementStandard,
        ),
        closeTo(3.0, 1e-6),
      );
      expect(CalculateurSolaire.surfaceVersPuissanceKwc(0.0), 0.0);
      expect(CalculateurSolaire.surfaceVersPuissanceKwc(-5.0), 0.0);
    });

    test('convertit correctement la puissance crête en surface', () {
      expect(
        CalculateurSolaire.puissanceKwcVersSurface(
          3.0,
          rendementPanneau: rendementStandard,
        ),
        closeTo(15.0, 1e-6),
      );
      expect(
        CalculateurSolaire.puissanceKwcVersSurface(
          6.0,
          rendementPanneau: rendementStandard,
        ),
        closeTo(30.0, 1e-6),
      );
      expect(CalculateurSolaire.puissanceKwcVersSurface(0.0), 0.0);
      expect(CalculateurSolaire.puissanceKwcVersSurface(-2.0), 0.0);
    });
  });

  group('CalculateurSolaire - Calcul de production', () {
    late DonneesNasaPower donneesNasaConstantes;
    late InstallationSolaire installationStandard;

    setUpAll(() {
      // Jeu de données partagé sur 2 années avec irradiance constante de 4.0 kWh/m²/jour
      final releves = <ReleveMensuel>[
        for (final annee in [2023, 2024])
          for (int mois = 1; mois <= 12; mois++)
            ReleveMensuel(
              annee: annee,
              mois: mois,
              temperatureC: 12.0,
              irradianceKwhM2Jour: 4.0,
            ),
      ];

      donneesNasaConstantes = DonneesNasaPower(
        anneeDebut: 2023,
        anneeFin: 2024,
        dateRecuperation: DateTime(2026, 1, 1),
        temperaturesAnnuelles: const {2023: 12.0, 2024: 12.0},
        irradiancesAnnuelles: const {2023: 4.0, 2024: 4.0},
        relevesMensuels: releves,
      );
    });

    setUp(() {
      installationStandard = const InstallationSolaire(
        surfaceM2: 15.0,
        puissanceCreteKwc: 3.0,
        rendementPanneau: 0.20,
        ratioPerformance: 0.80,
      );
    });

    tearDown(() {
      installationStandard = const InstallationSolaire();
    });

    tearDownAll(() {
      // Libération explicite des références partagées en fin de suite
      donneesNasaConstantes = DonneesNasaPower(
        anneeDebut: 0,
        anneeFin: 0,
        dateRecuperation: DateTime.fromMillisecondsSinceEpoch(0),
        temperaturesAnnuelles: const {},
        irradiancesAnnuelles: const {},
        relevesMensuels: const [],
      );
    });

    test('calcule la production mensuelle et annuelle pour une installation standard', () {
      final resultat = CalculateurSolaire.calculerProduction(
        installation: installationStandard,
        donneesNasa: donneesNasaConstantes,
      );

      // Janvier (31 jours) : 3.0 kWc * 4.0 * 0.80 * 31 = 297.6 kWh
      expect(resultat.productionMensuelleKwh[1], closeTo(297.6, 1e-4));
      // Février (28.25 jours) : 3.0 kWc * 4.0 * 0.80 * 28.25 = 271.2 kWh
      expect(resultat.productionMensuelleKwh[2], closeTo(271.2, 1e-4));
      // Avril (30 jours) : 3.0 kWc * 4.0 * 0.80 * 30 = 288.0 kWh
      expect(resultat.productionMensuelleKwh[4], closeTo(288.0, 1e-4));

      // Année complète (365.25 jours) : 3.0 * 4.0 * 0.80 * 365.25 = 3506.4 kWh
      expect(resultat.productionAnnuelleKwh, closeTo(3506.4, 1e-4));
      expect(resultat.irradianceMoyenneAnnuelleKwhM2Jour, closeTo(4.0, 1e-6));
      expect(resultat.productibleSpecifiqueKwhParKwc, closeTo(1168.8, 1e-4));
    });

    test('adapte proportionnellement la production lors d’un changement de puissance', () {
      final doubleInstallation = installationStandard.copierAvec(
        surfaceM2: 30.0,
        puissanceCreteKwc: 6.0,
      );

      final resultatStandard = CalculateurSolaire.calculerProduction(
        installation: installationStandard,
        donneesNasa: donneesNasaConstantes,
      );
      final resultatDouble = CalculateurSolaire.calculerProduction(
        installation: doubleInstallation,
        donneesNasa: donneesNasaConstantes,
      );

      expect(
        resultatDouble.productionAnnuelleKwh,
        closeTo(resultatStandard.productionAnnuelleKwh * 2, 1e-4),
      );
    });

    test('retourne zéro sans erreur si aucun relevé mensuel n’est disponible', () {
      final donneesVides = DonneesNasaPower(
        anneeDebut: 2024,
        anneeFin: 2024,
        dateRecuperation: DateTime(2026, 1, 1),
        temperaturesAnnuelles: const {},
        irradiancesAnnuelles: const {},
        relevesMensuels: const [],
      );

      final resultat = CalculateurSolaire.calculerProduction(
        installation: installationStandard,
        donneesNasa: donneesVides,
      );

      expect(resultat.productionAnnuelleKwh, 0.0);
      expect(resultat.irradianceMoyenneAnnuelleKwhM2Jour, 0.0);
      expect(resultat.productibleSpecifiqueKwhParKwc, 0.0);
      expect(resultat.productionMensuelleKwh.length, 12);
    });
  });
}
