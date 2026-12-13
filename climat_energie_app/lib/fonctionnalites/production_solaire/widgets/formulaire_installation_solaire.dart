import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../socle/constantes/constantes_solaires.dart';
import '../../../socle/theme/theme_application.dart';
import '../modeles/installation_solaire.dart';

final _formateurNombreDecimal = TextInputFormatter.withFunction((
  oldValue,
  newValue,
) {
  final saisieValide = RegExp(r'^\d*[.,]?\d*$').hasMatch(newValue.text);
  return saisieValide ? newValue : oldValue;
});

class FormulaireInstallationSolaire extends StatefulWidget {
  const FormulaireInstallationSolaire({
    super.key,
    required this.installation,
    required this.onSurfaceModifiee,
    required this.onPuissanceModifiee,
    required this.onRendementModifie,
  });

  final InstallationSolaire installation;
  final ValueChanged<double> onSurfaceModifiee;
  final ValueChanged<double> onPuissanceModifiee;
  final ValueChanged<double> onRendementModifie;

  @override
  State<FormulaireInstallationSolaire> createState() =>
      _FormulaireInstallationSolaireState();
}

class _FormulaireInstallationSolaireState
    extends State<FormulaireInstallationSolaire> {
  late final TextEditingController _controleurSurface;
  late final TextEditingController _controleurPuissance;
  final FocusNode _focusSurface = FocusNode();
  final FocusNode _focusPuissance = FocusNode();

  @override
  void initState() {
    super.initState();
    _controleurSurface = TextEditingController(
      text: _formaterNombre(widget.installation.surfaceM2),
    );
    _controleurPuissance = TextEditingController(
      text: _formaterNombre(widget.installation.puissanceCreteKwc),
    );
  }

  @override
  void didUpdateWidget(covariant FormulaireInstallationSolaire oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Met à jour le champ opposé (ou les deux si clic sur un préréglage)
    // sans écraser la saisie en cours de l'utilisateur.
    if (!_focusSurface.hasFocus &&
        oldWidget.installation.surfaceM2 != widget.installation.surfaceM2) {
      _controleurSurface.text = _formaterNombre(widget.installation.surfaceM2);
    }
    if (!_focusPuissance.hasFocus &&
        oldWidget.installation.puissanceCreteKwc !=
            widget.installation.puissanceCreteKwc) {
      _controleurPuissance.text =
          _formaterNombre(widget.installation.puissanceCreteKwc);
    }
  }

  @override
  void dispose() {
    _controleurSurface.dispose();
    _controleurPuissance.dispose();
    _focusSurface.dispose();
    _focusPuissance.dispose();
    super.dispose();
  }

  String _formaterNombre(double valeur) {
    if (valeur == valeur.roundToDouble()) {
      return valeur.toStringAsFixed(0);
    }
    return valeur.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  double? _parserSaisie(String texte) {
    final nettoye = texte.trim().replaceAll(',', '.');
    if (nettoye.isEmpty) return 0.0;
    return double.tryParse(nettoye);
  }

  @override
  Widget build(BuildContext context) {
    final rendementPourcent =
        (widget.installation.rendementPanneau * 100).toStringAsFixed(0);
    final ratioPourcent =
        (widget.installation.ratioPerformance * 100).toStringAsFixed(0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.solar_power_outlined,
                    color: ThemeApplication.vert, size: 20),
                SizedBox(width: 8),
                Text(
                  'Dimensionnement de l\'installation',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: ThemeApplication.texte,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controleurSurface,
                    focusNode: _focusSurface,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [_formateurNombreDecimal],
                    decoration: const InputDecoration(
                      labelText: 'Surface',
                      suffixText: 'm²',
                    ),
                    onChanged: (valeur) {
                      final parsed = _parserSaisie(valeur);
                      if (parsed != null) {
                        widget.onSurfaceModifiee(parsed);
                      }
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(Icons.sync_alt, color: ThemeApplication.texte2),
                ),
                Expanded(
                  child: TextField(
                    controller: _controleurPuissance,
                    focusNode: _focusPuissance,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [_formateurNombreDecimal],
                    decoration: const InputDecoration(
                      labelText: 'Puissance crête',
                      suffixText: 'kWc',
                    ),
                    onChanged: (valeur) {
                      final parsed = _parserSaisie(valeur);
                      if (parsed != null) {
                        widget.onPuissanceModifiee(parsed);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Raccourcis de puissances résidentielles courantes
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [3.0, 6.0, 9.0].map((kwc) {
                final estSelectionne =
                    (widget.installation.puissanceCreteKwc - kwc).abs() < 0.01;
                return ChoiceChip(
                  label: Text('${kwc.toStringAsFixed(0)} kWc'),
                  selected: estSelectionne,
                  selectedColor: ThemeApplication.vertClair,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) {
                    FocusScope.of(context).unfocus();
                    widget.onPuissanceModifiee(kwc);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rendement des panneaux',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: ThemeApplication.texte,
                  ),
                ),
                Text(
                  '$rendementPourcent % (${widget.installation.rendementPanneau.toStringAsFixed(2)} kWc/m²)',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ThemeApplication.vert,
                  ),
                ),
              ],
            ),
            Slider(
              value: (widget.installation.rendementPanneau * 100)
                  .clamp(14.0, 24.0),
              min: 14,
              max: 24,
              divisions: 10,
              label: '$rendementPourcent %',
              onChanged: (valeurPourcent) {
                FocusScope.of(context).unfocus();
                widget.onRendementModifie(valeurPourcent / 100.0);
              },
            ),
            Text(
              'Ratio de performance système : $ratioPourcent % (pertes onduleur, câbles et température).',
              style: const TextStyle(
                fontSize: 11,
                color: ThemeApplication.texte2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}