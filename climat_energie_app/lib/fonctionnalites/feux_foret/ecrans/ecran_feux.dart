import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../socle/modeles/lieu.dart';
import '../../../socle/fournisseurs/fournisseur_lieu.dart';
import '../../../socle/fournisseurs/fournisseur_parametres.dart';
import '../../../socle/theme/theme_application.dart';

import '../../../socle/widgets/vues_etat/vue_chargement.dart';
import '../../../socle/widgets/vues_etat/vue_erreur.dart';
import '../../../socle/widgets/vues_etat/vue_aucun_resultat.dart';

import '../fournisseurs/fournisseur_feux.dart';
import '../domaine/calculateur_feux.dart';
import '../widgets/carte_detections_feux.dart';

class EcranFeux extends StatefulWidget {
  const EcranFeux({super.key});

  @override
  State<EcranFeux> createState() => _EcranFeuxState();
}

class _EcranFeuxState extends State<EcranFeux> {
  late DateTime _dateDebut;
  late DateTime _dateFin;

  String? _cleLieuRecherche;

  @override
  void initState() {
    super.initState();

    final DateTime aujourdHui = DateTime.now();

    // par défaut les sept derniers jours
    _dateDebut = DateTime(aujourdHui.year, aujourdHui.month, aujourdHui.day - 7);

    _dateFin = DateTime(aujourdHui.year, aujourdHui.month, aujourdHui.day - 1);
  }

  /// permet de sélectionner la date de début ou de fin
  Future<void> choisirDate(bool debut) async {
    final DateTime? date = await showDatePicker( // widget flutter qui affiche un calendrier
      context: context,
      initialDate: debut ? _dateDebut : _dateFin,
      firstDate: DateTime(2018, 4, 1),
      lastDate: DateTime.now(),
    );

    if (date != null && mounted) {
      setState(() {
        if (debut) {
          _dateDebut = date;
        } else {
          _dateFin = date;
        }

        // les anciens résultats ne correspondent plus à la période
        _cleLieuRecherche = null;
      });
    }
  }

  /// transforme une date au format JJ/MM/AAAA
  String formaterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  /// lance la recherche pour le lieu et la période sélectionnés
  Future<void> rechercher() async {
    final lieu = context.read<FournisseurLieu>().lieuActuel;

    final cleApi = context.read<FournisseurParametres>().cleApiFirms;

    final fournisseur = context.read<FournisseurFeux>();

    if (cleApi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez renseigner la clé FIRMS dans les paramètres.'),
        ),
      );
      return;
    }

    if (_dateDebut.isAfter(_dateFin)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La période sélectionnée est invalide.'),
        ),
      );
      return;
    }

    setState(() {
      _cleLieuRecherche = lieu.cleCache;
    });

    await fournisseur.rechercherDetections(lieu, _dateDebut, _dateFin, cleApi);
  }

  /// affiche les résultats ou les différents états de la recherche
  Widget afficherResultats(FournisseurFeux fournisseur, Lieu lieu) {
    if (fournisseur.chargementEnCours) {
      return const VueChargement();
    }

    if (!fournisseur.rechercheEffectuee || _cleLieuRecherche != lieu.cleCache) {
      return const Text(
        'Sélectionnez une période et lancez une recherche.',
        textAlign: TextAlign.center,
      );
    }

    if (fournisseur.erreur != null) {
      return VueErreur(
        message: fournisseur.erreur!,
        reessayer: rechercher,
      );
    }

    if (fournisseur.detections.isEmpty) {
      return VueAucunResultat(
        message: 'Aucune détection sur cette période.',
        reessayer: rechercher,
      );
    }

    final detections = fournisseur.detections;

    final compteur = CalculateurFeux.compterParJour(detections);

    final jourMax = CalculateurFeux.jourPlusActif(compteur);

    final double? frpMax = CalculateurFeux.frpMaximal(detections);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${detections.length} détections',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: ThemeApplication.orange,
                  ),
                ),

                const Divider(),

                if (jourMax != null)
                  Text(
                    'Jour le plus actif : ${formaterDate(jourMax)}'
                    ' (${compteur[jourMax]} détections)',
                  ),

                const SizedBox(height: 8),

                Text(
                  frpMax == null
                      ? 'FRP maximal : indisponible'
                      : 'FRP maximal : ${frpMax.toStringAsFixed(1)} MW',
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        CarteDetections(lieu: lieu, detections: detections),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final fournisseur = context.watch<FournisseurFeux>();

    final lieu = context.watch<FournisseurLieu>().lieuActuel;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Période de recherche',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Text('Date de début'),
                            OutlinedButton(
                              onPressed: fournisseur.chargementEnCours
                                  ? null
                                  : () => choisirDate(true),
                              child: Text(formaterDate(_dateDebut)),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Column(
                          children: [
                            const Text('Date de fin'),
                            OutlinedButton(
                              onPressed: fournisseur.chargementEnCours
                                  ? null
                                  : () => choisirDate(false),
                              child: Text(formaterDate(_dateFin)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Zone de recherche : 50 km de chaque côté du lieu.',
                    style: TextStyle(
                      fontSize: 12,
                      color: ThemeApplication.texte2,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: fournisseur.chargementEnCours
                        ? null
                        : rechercher,
                    child: const Text('Rechercher'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          afficherResultats(fournisseur, lieu),

          const SizedBox(height: 12),

          const Text(
            'Une détection correspond à un pixel chaud et non à un incendie distinct. '
            'Un même incendie peut produire plusieurs détections.',
            style: TextStyle(
              fontSize: 12,
              color: ThemeApplication.texte2,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Source des données : NASA FIRMS',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: ThemeApplication.texte2,
            ),
          ),
        ],
      ),
    );
  }
}