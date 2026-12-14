import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../socle/modeles/lieu.dart';

class CarteSelectionLieu extends StatefulWidget {
  const CarteSelectionLieu({
    super.key,
    required this.lieuSelectionne,
    this.onPositionSelectionnee,
    this.chargementEnCours = false,
    this.afficherAide = true,
    this.marqueursSupplementaires = const [],
    this.zoomInitial = 12.0,
  });

  final Lieu lieuSelectionne;
  final void Function(double latitude, double longitude)? onPositionSelectionnee;
  final bool chargementEnCours;
  final bool afficherAide;
  final List<Marker> marqueursSupplementaires;
  final double zoomInitial;

  @override
  State<CarteSelectionLieu> createState() => _CarteSelectionLieuState();
}

class _CarteSelectionLieuState extends State<CarteSelectionLieu> {
  late final MapController _controleurCarte;

  @override
  void initState() {
    super.initState();
    _controleurCarte = MapController();
  }

  @override
  void didUpdateWidget(covariant CarteSelectionLieu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lieuSelectionne.latitude !=
            widget.lieuSelectionne.latitude ||
        oldWidget.lieuSelectionne.longitude !=
            widget.lieuSelectionne.longitude) {
      _controleurCarte.move(
        LatLng(
          widget.lieuSelectionne.latitude,
          widget.lieuSelectionne.longitude,
        ),
        _controleurCarte.camera.zoom,
      );
    }
  }

  @override
  void dispose() {
    _controleurCarte.dispose();
    super.dispose();
  }

  void _zoomer(double delta) {
    final zoomActuel = _controleurCarte.camera.zoom;
    final nouveauZoom = (zoomActuel + delta).clamp(3.0, 18.0);
    _controleurCarte.move(_controleurCarte.camera.center, nouveauZoom);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurPrincipale = theme.colorScheme.primary;
    final positionActuelle = LatLng(
      widget.lieuSelectionne.latitude,
      widget.lieuSelectionne.longitude,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _controleurCarte,
            options: MapOptions(
              initialCenter: positionActuelle,
              initialZoom: widget.zoomInitial,
              minZoom: 3.0,
              maxZoom: 18.0,
              onLongPress: (_, point) {
                widget.onPositionSelectionnee?.call(point.latitude, point.longitude);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'github.com.Naaimaaa.Projet_DevMultiplateformes.climat_energie_app',
              ),
              MarkerLayer(
                markers: [
                  ...widget.marqueursSupplementaires,
                  Marker(
                    point: positionActuelle,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: Icon(
                      Icons.location_pin,
                      size: 44,
                      color: couleurPrincipale,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Bulle d'aide en haut à gauche
          if (widget.afficherAide)
            Positioned(
              top: 12,
              left: 12,
              right: 64,
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    'Effectuez un appui long sur la carte pour sélectionner un lieu',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),

          // Boutons + et - en haut à droite
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => _zoomer(1.0),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.add, size: 20),
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: theme.dividerColor.withValues(alpha: 0.3),
                  ),
                  InkWell(
                    onTap: () => _zoomer(-1.0),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(12),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.remove, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Indicateur pendant la résolution d'adresse Nominatim
          if (widget.chargementEnCours)
            Positioned(
              bottom: 38,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Recherche du lieu...',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

          // Attribution légale OpenStreetMap en bas à droite
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
