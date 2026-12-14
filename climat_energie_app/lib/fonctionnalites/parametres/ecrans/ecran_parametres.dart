import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../socle/theme/theme_application.dart';
import '../../../socle/fournisseurs/fournisseur_parametres.dart';

class EcranParametres extends StatefulWidget {
  const EcranParametres({super.key});

  @override
  State<EcranParametres> createState() => _EcranParametresState();
}

class _EcranParametresState extends State<EcranParametres> {
  late final TextEditingController _controleurCle; // permet de manipuler le contenu du champs de saisie

  bool _masquerCle = true;
  bool _enregistreeMessage = false;

  @override
  void initState() {
    super.initState();

    // récupération de la clé actuellement utilisée
    final FournisseurParametres fournisseur = context.read<FournisseurParametres>();

    _controleurCle = TextEditingController(text: fournisseur.cleApiFirms);
  }

  // suppression de l'état
  @override
  void dispose() {
    _controleurCle.dispose();
    super.dispose();
  }

  // visibilité de la clé
  void modifierVisibilite() {
    setState(() {
      _masquerCle = !_masquerCle;
    });
  }

  // enregistre la clé à l'aide du fournisseur
  Future<void> enregistrerCle() async {
    String cle = _controleurCle.text.trim();
    final gestionnaireBandeau = ScaffoldMessenger.of(context);

    if (cle.isEmpty) {
      gestionnaireBandeau.showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Veuillez saisir une clé API.'),
        ),
      );
      return;
    }

    final FournisseurParametres fournisseur = context.read<FournisseurParametres>();

    try {
      // sauvegarde de la clé
      await fournisseur.mettreAJourCleFirms(cle);
      if (!context.mounted) return;

      setState(() {
        _enregistreeMessage = true;
        _masquerCle = true;
      });

    } catch (e) {
      gestionnaireBandeau.showSnackBar(
        const SnackBar(
          content: Text('Impossible d’enregistrer la clé API.'),
        ),
      );
    }
  }

  // ouvre le site de la NASA pour obtenir une clé
  Future<void> ouvrirSiteNasa() async {
    final Uri url = Uri.parse('https://firms.modaps.eosdis.nasa.gov/api/map_key/');
    final gestionnaireBandeau = ScaffoldMessenger.of(context);

    try {
      final bool ouvert = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!ouvert) {
        throw Exception('Impossible d’ouvrir le lien');
      }
    } catch (e) {
      gestionnaireBandeau.showSnackBar(
        const SnackBar(
          content: Text('Impossible d’ouvrir le site de la NASA.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const IconData cleIcon = Icons.key;
    const IconData visibleIcon = Icons.visibility_outlined;
    const IconData invisibleIcon = Icons.visibility_off_outlined;
    const IconData lienIcon = Icons.open_in_new;
    const IconData succesIcon = Icons.check_circle_outline;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              cleIcon,
                              color: ThemeApplication.orange,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Configuration NASA FIRMS',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          '''Une clé API personnelle est nécessaire pour interroger les détections de feux avec le service NASA FIRMS.''',
                          style: TextStyle(
                            color: ThemeApplication.texte2,
                          ),
                        ),

                        const SizedBox(height: 16),

                        const Text(
                          'Clé API',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextField(
                          controller: _controleurCle,
                          obscureText: _masquerCle,
                          decoration: InputDecoration(
                            hintText: 'Saisissez votre clé API', //quand le champs est vide
                            suffixIcon: IconButton(
                              onPressed: modifierVisibilite,
                              icon: Icon(_masquerCle ? visibleIcon : invisibleIcon),
                            ),
                          ),

                          // appelé quand l'utilisateur modifie le contenu
                          onChanged: (valeur) {
                            setState(() {
                              _enregistreeMessage = false;
                            });
                          },
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: enregistrerCle,
                            child: const Text('Enregistrer'),
                          ),
                        ),

                        Center(
                          child: TextButton.icon(
                            onPressed: ouvrirSiteNasa,
                            icon: const Icon(lienIcon, size: 16),
                            label: const Text(
                              'Obtenir une clé API gratuite',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Message affiché après l'enregistrement
                if (_enregistreeMessage)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ThemeApplication.vertClair,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          succesIcon,
                          color: ThemeApplication.vert,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Clé API enregistrée avec succès '
                            'sur votre appareil.',
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}