import 'package:climat_energie_app/fonctionnalites/production_solaire/fournisseurs/fournisseur_simulation_solaire.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/fournisseurs/fournisseur_rentabilite.dart';
import 'package:climat_energie_app/fonctionnalites/rentabilite/widgets/graphique_amortissement.dart';
import 'package:climat_energie_app/socle/constantes/constantes_solaires.dart';
import 'package:climat_energie_app/socle/fournisseurs/fournisseur_climat_solaire.dart';
import 'package:climat_energie_app/socle/fournisseurs/fournisseur_lieu.dart';
import 'package:climat_energie_app/socle/theme/theme_application.dart';
import 'package:climat_energie_app/socle/widgets/vues_etat/vue_aucun_resultat.dart';
import 'package:climat_energie_app/socle/widgets/vues_etat/vue_chargement.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

final _formateurMontantDecimal = TextInputFormatter.withFunction((
  oldValue,
  newValue,
) {
  final saisieValide = RegExp(r'^\d*[.,]?\d*$').hasMatch(newValue.text);
  return saisieValide ? newValue : oldValue;
});

class EcranRentabilite extends StatefulWidget {
  const EcranRentabilite({super.key});

  @override
  State<EcranRentabilite> createState() => _EcranRentabiliteState();
}

class _EcranRentabiliteState extends State<EcranRentabilite> {
  late final TextEditingController _controleurCout;
  final FocusNode _focusCout = FocusNode();
  late final TextEditingController _controleurTarifRevente;
  final FocusNode _focusTarifRevente = FocusNode();
  FournisseurRentabilite? _fournisseurEcoute;

  @override
  void initState() {
    super.initState();
    final fournisseur = context.read<FournisseurRentabilite>();
    _controleurCout = TextEditingController(
      text: fournisseur.coutInstallationEur.toStringAsFixed(0),
    );
    _controleurTarifRevente = TextEditingController(
      text: fournisseur.tarifRachatSurplusEur.toStringAsFixed(4),
    );
    _focusCout.addListener(_gererChangementFocusCout);
    _focusTarifRevente.addListener(_gererChangementFocusTarifRevente);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final fournisseur = context.read<FournisseurRentabilite>();
    if (identical(_fournisseurEcoute, fournisseur)) return;

    _fournisseurEcoute?.removeListener(_synchroniserChamps);
    _fournisseurEcoute = fournisseur;
    fournisseur.addListener(_synchroniserChamps);
    _synchroniserChamps();
  }

  void _synchroniserChamps() {
    _synchroniserCout();
    _synchroniserTarifRevente();
  }

  void _gererChangementFocusCout() {
    if (!_focusCout.hasFocus) {
      _synchroniserCout();
    }
  }

  void _synchroniserCout() {
    final fournisseur = _fournisseurEcoute;
    if (!mounted || _focusCout.hasFocus || fournisseur == null) return;

    final texteAttendu = fournisseur.coutInstallationEur.toStringAsFixed(0);
    if (_controleurCout.text != texteAttendu) {
      _controleurCout.text = texteAttendu;
    }
  }

  void _gererChangementFocusTarifRevente() {
    if (!_focusTarifRevente.hasFocus) {
      _synchroniserTarifRevente();
    }
  }

  void _synchroniserTarifRevente() {
    final fournisseur = _fournisseurEcoute;
    if (!mounted || _focusTarifRevente.hasFocus || fournisseur == null) return;

    final texteAttendu = fournisseur.tarifRachatSurplusEur.toStringAsFixed(4);
    if (_controleurTarifRevente.text != texteAttendu) {
      _controleurTarifRevente.text = texteAttendu;
    }
  }

  final _formateurTarifQuatreDecimales = TextInputFormatter.withFunction((
    oldValue,
    newValue,
  ) {
    final texte = newValue.text;
    if (!RegExp(r'^\d*([.,]\d{0,4})?$').hasMatch(texte)) {
      return oldValue;
    }
    final normalise = texte.replaceAll(',', '.');
    if (normalise.isEmpty || normalise == '.') {
      return newValue;
    }
    final valeur = double.tryParse(normalise);
    if (valeur == null || valeur > FournisseurRentabilite.tarifRachatSurplusMaxEur) {
      return oldValue;
    }
    return newValue;
  });

  @override
  void dispose() {
    _fournisseurEcoute?.removeListener(_synchroniserChamps);
    _focusCout.removeListener(_gererChangementFocusCout);
    _focusTarifRevente.removeListener(_gererChangementFocusTarifRevente);
    _controleurCout.dispose();
    _focusCout.dispose();
    _controleurTarifRevente.dispose();
    _focusTarifRevente.dispose();
    super.dispose();
  }

  String _formaterEuros(double valeur) {
    final arrondi = valeur.round().toString();
    return '${arrondi.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]} ')} €';
  }

  @override
  Widget build(BuildContext context) {
    final simulation = context.watch<FournisseurSimulationSolaire>();
    final rentabilite = context.watch<FournisseurRentabilite>();
    final horizonAnnees = rentabilite.horizonProjectionAnnees;

    if (simulation.chargementEnCours) {
      return const VueChargement();
    }

    final resultat = rentabilite.resultat;
    if (resultat == null) {
      return VueAucunResultat(
        message:
            'Aucune donnée de production disponible pour calculer la rentabilité.',
        reessayer: () {
          final lieu = context.read<FournisseurLieu>().lieuActuel;
          context
              .read<FournisseurClimatSolaire>()
              .chargerPourLieu(lieu, forcerRafraichissement: true);
        },
      );
    }

    final tauxAutoPourcent = (rentabilite.tauxAutoconsommation * 100).round();
    final tarifCre = rentabilite.tarifCre;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.euro_outlined,
                              color: ThemeApplication.vert, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Paramètres financiers',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: ThemeApplication.texte,
                            ),
                          ),
                        ],
                      ),
                      if (rentabilite.coutPersonnaliseParDevis)
                        TextButton.icon(
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            rentabilite.reinitialiserCoutEstime();
                          },
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Estimation'),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _controleurCout,
                    focusNode: _focusCout,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [_formateurMontantDecimal],
                    decoration: InputDecoration(
                      labelText: rentabilite.coutPersonnaliseParDevis
                          ? 'Montant de votre devis'
                          : 'Coût estimé (${rentabilite.puissanceKwcActuelle.toStringAsFixed(1)} kWc)',
                      suffixText: '€',
                    ),
                    onChanged: (valeur) {
                      final nettoye = valeur.trim().replaceAll(',', '.');
                      final parsed =
                          nettoye.isEmpty ? 0.0 : double.tryParse(nettoye);
                      if (parsed != null) {
                        rentabilite.modifierCoutDevisEur(parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controleurTarifRevente,
                          focusNode: _focusTarifRevente,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [_formateurTarifQuatreDecimales],
                          decoration: InputDecoration(
                            labelText: rentabilite.tarifReventePersonnalise
                                ? 'Tarif de revente personnalisé'
                                : 'Tarif revente surplus (${ConstantesSolaires.dateTarifRachatSurplus})',
                            suffixText: '€/kWh',
                          ),
                          onChanged: (valeur) {
                            final nettoye = valeur.trim().replaceAll(',', '.');
                            final parsed = nettoye.isEmpty
                                ? 0.0
                                : double.tryParse(nettoye);
                            if (parsed != null) {
                              rentabilite.modifierTarifRachatSurplusEur(parsed);
                            }
                          },
                        ),
                      ),
                      if (rentabilite.tarifReventePersonnalise) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Rétablir le tarif EDF OA',
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            rentabilite.reinitialiserTarifRachatSurplus();
                          },
                          icon: const Icon(Icons.refresh, size: 20),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Taux d\'autoconsommation',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ThemeApplication.texte,
                        ),
                      ),
                      Text(
                        '$tauxAutoPourcent %',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: ThemeApplication.vert,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: rentabilite.tauxAutoconsommation * 100,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    label: '$tauxAutoPourcent %',
                    onChanged: (valeurPourcent) {
                      FocusScope.of(context).unfocus();
                      rentabilite
                          .modifierTauxAutoconsommation(valeurPourcent / 100.0);
                    },
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Durée de projection',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ThemeApplication.texte,
                        ),
                      ),
                      Text(
                        '$horizonAnnees ans',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: ThemeApplication.vert,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: horizonAnnees.toDouble(),
                    min: 10,
                    max: 40,
                    divisions: 30,
                    label: '$horizonAnnees ans',
                    onChanged: (valeurAnnees) {
                      FocusScope.of(context).unfocus();
                      rentabilite
                          .modifierHorizonProjectionAnnees(valeurAnnees.round());
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Temps de retour sur investissement',
                    style: TextStyle(
                      fontSize: 13,
                      color: ThemeApplication.texte2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    resultat.estRentable
                        ? '${resultat.anneeAmortissement!.toStringAsFixed(1)} ans'
                        : 'Supérieur à $horizonAnnees ans',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: resultat.estRentable
                          ? ThemeApplication.vert
                          : ThemeApplication.orange,
                    ),
                  ),
                  const Divider(height: 20, color: ThemeApplication.bordure),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Gain annuel total',
                              style: TextStyle(
                                fontSize: 11,
                                color: ThemeApplication.texte2,
                              ),
                            ),
                            Text(
                              '${_formaterEuros(resultat.gainAnnuelTotalEur)} / an',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: ThemeApplication.texte,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bilan net à $horizonAnnees ans',
                              style: const TextStyle(
                                fontSize: 11,
                                color: ThemeApplication.texte2,
                              ),
                            ),
                            Text(
                              '${resultat.bilanNetEur >= 0 ? '+' : ''}${_formaterEuros(resultat.bilanNetEur)}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: resultat.bilanNetEur >= 0
                                    ? ThemeApplication.vert
                                    : ThemeApplication.orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Détail annuel : ${_formaterEuros(resultat.economieAutoconsommationEur)} économisés '
                    '(${resultat.kwhAutoconsommes.round()} kWh autoconsommés) + '
                    '${_formaterEuros(resultat.revenuReventeSurplusEur)} de surplus revendu '
                    '(${resultat.kwhInjectesSurplus.round()} kWh).',
                    style: const TextStyle(
                      fontSize: 12,
                      color: ThemeApplication.texte2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GraphiqueAmortissement(
            horizonAnnees: horizonAnnees,
            projection: resultat.projection,
            coutInstallationEur: resultat.coutInstallationEur,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hypothèses et sources tarifaires',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ThemeApplication.texte,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '• Tarif achat réseau (CRE Option Base) : '
                    '${tarifCre.prixKwhTtc.toStringAsFixed(4)} €/kWh TTC '
                    '(${tarifCre.dateReference} — '
                    '${tarifCre.estDepuisApi ? 'API data.gouv.fr' : 'valeur de secours'}'
                    '${tarifCre.raisonRepli == null ? '' : ' : ${tarifCre.raisonRepli}'}).\n'
                    '• Tarif revente surplus : '
                    '${rentabilite.tarifRachatSurplusEur.toStringAsFixed(4)} €/kWh '
                    '(${rentabilite.tarifReventePersonnalise ? 'personnalisé' : 'EDF OA — ${ConstantesSolaires.dateTarifRachatSurplus}'}).\n'
                    '• Coût de référence sans devis : '
                    '${ConstantesSolaires.coutReferenceParKwc.round()} €/kWc.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: ThemeApplication.texte2,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}