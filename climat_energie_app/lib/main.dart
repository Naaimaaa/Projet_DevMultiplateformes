import 'package:climat_energie_app/fonctionnalites/rentabilite/fournisseurs/fournisseur_rentabilite.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/services/service_tarif_cre.dart';
import 'package:climat_energie_app/socle/services/service_localisation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'fonctionnalites/production_solaire/fournisseurs/fournisseur_simulation_solaire.dart';
import 'socle/fournisseurs/fournisseur_climat_solaire.dart';
import 'socle/fournisseurs/fournisseur_lieu.dart';
import 'socle/fournisseurs/fournisseur_parametres.dart';
import 'socle/services/service_nasa_power.dart';
import 'socle/services/service_stockage.dart';
import 'socle/theme/theme_application.dart';
import 'socle/widgets/squelette_principal.dart';

import 'fonctionnalites/feux_foret/services/service_nasa_firms.dart';
import 'fonctionnalites/feux_foret/fournisseurs/fournisseur_feux.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Prépare le stockage partagé par les fournisseurs et les services de données.
  final serviceStockage = await ServiceStockage.creer();
  final serviceNasaPower = ServiceNasaPower(serviceStockage);
  final serviceLocalisation = ServiceLocalisation();
  final serviceNasaFirms = ServiceNasaFirms();

  runApp(
    MultiProvider(
      providers: [
        // Paramètres (clé API NASA FIRMS)
        ChangeNotifierProvider(
          create: (_) =>
              FournisseurParametres(serviceStockage),
        ),
        // Lieu actif et liste des favoris
        ChangeNotifierProvider(
          create: (_) =>
              FournisseurLieu(serviceStockage, serviceLocalisation)
                ..utiliserPositionActuelle(),
        ), // Remplace le lieu par défaut si la position GPS est disponible.
        // Données météo/solaires (NASA POWER) du lieu actif
        ChangeNotifierProxyProvider<FournisseurLieu, FournisseurClimatSolaire>(
          create: (_) => FournisseurClimatSolaire(serviceNasaPower),
          update: (_, fournisseurLieu, fournisseurClimatSolaire) {
            final fournisseur = fournisseurClimatSolaire ??
                FournisseurClimatSolaire(serviceNasaPower);
            // Déclenche le chargement NASA POWER dès que le lieu actif change
            fournisseur.chargerPourLieu(fournisseurLieu.lieuActuel);
            return fournisseur;
          },
        ),
        // Détections de feux de forêt (NASA FIRMS)
        ChangeNotifierProvider(
          create: (_) => FournisseurFeux(serviceNasaFirms),
        ),
        // Simulation de production photovoltaïque liée aux données solaires du lieu actif
        ChangeNotifierProxyProvider<FournisseurClimatSolaire,
            FournisseurSimulationSolaire>(
          create: (_) => FournisseurSimulationSolaire(),
          update: (_, fournisseurClimat, fournisseurSimulation) {
            final simulation =
                fournisseurSimulation ?? FournisseurSimulationSolaire();
            simulation.synchroniserAvecClimat(fournisseurClimat);
            return simulation;
          },
        ),
        ChangeNotifierProxyProvider<FournisseurSimulationSolaire,
            FournisseurRentabilite>(
          create: (_) =>
              FournisseurRentabilite(ServiceTarifCre())..initialiserTarifCre(),
          update: (_, simulation, fournisseurRentabilite) {
            final rentabilite = fournisseurRentabilite ??
                (FournisseurRentabilite(ServiceTarifCre())
                  ..initialiserTarifCre());
            rentabilite.synchroniserAvecSimulation(simulation);
            return rentabilite;
          },
        ),
      ],
      child: const ApplicationClimatEnergieApp(),
    ),
  );
}

class ApplicationClimatEnergieApp extends StatelessWidget {
  const ApplicationClimatEnergieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClimatEnergieApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeApplication.themeClair,
      home: const SquelettePrincipal(),
    );
  }
}
