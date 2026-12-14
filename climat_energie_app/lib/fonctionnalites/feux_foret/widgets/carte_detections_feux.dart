import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../socle/modeles/lieu.dart';
import '../../../socle/theme/theme_application.dart';
import '../../recherche_lieu/widgets/carte_selection_lieu.dart';
import '../modeles/detection_feu.dart';

class CarteDetections extends StatelessWidget {
  final Lieu lieu;
  final List<DetectionFeu> detections;

  const CarteDetections({
    super.key,
    required this.lieu,
    required this.detections,
  });

  @override
  Widget build(BuildContext context) {
    final List<Marker> marqueurs = [];

    // création d'un marqueur pour chaque détection
    for (DetectionFeu detection in detections) {
      marqueurs.add(
        Marker(
          point: LatLng(detection.latitude, detection.longitude),
          width: 15,
          height: 15,
          child: const Icon(
            Icons.circle,
            color: ThemeApplication.orange,
            size: 12,
          ),
        ),
      );
    }

    return SizedBox(
      height: 300,
      child: CarteSelectionLieu(
        lieuSelectionne: lieu,
        afficherAide: false,
        zoomInitial: 8.0,
        marqueursSupplementaires: marqueurs,
      ),
    );
  }
}