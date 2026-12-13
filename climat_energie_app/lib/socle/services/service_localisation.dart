import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class ServiceLocalisation {
  /// Retourne les coordonnées GPS actuelles sous forme de record.
  ///
  /// Sur Android, essaie d'abord le fournisseur de position standard, puis le
  /// LocationManager natif et enfin la dernière position connue.
  Future<({double latitude, double longitude})>
  obtenirPositionActuelle() async {
    final serviceActive = await Geolocator.isLocationServiceEnabled();
    if (!serviceActive) {
      throw Exception('Le GPS est désactivé sur votre appareil.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Permission de localisation refusée.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Permission de localisation refusée définitivement. '
        'Activez-la dans les paramètres de l\'application.',
      );
    }

    Position? position;

    // Le délai court évite de bloquer longtemps la sélection du lieu.
    try {
      // Essaie d'abord le fournisseur de localisation par défaut.
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 2),
        ),
      );
    } catch (_) {
      // Repli sur LocationManager natif Android
      if (defaultTargetPlatform == TargetPlatform.android) {
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: AndroidSettings(
              accuracy: LocationAccuracy.medium,
              forceLocationManager: true,
              timeLimit: const Duration(seconds: 3),
            ),
          );
        } catch (_) {
          // Repli sur la dernière position connue
          position = await Geolocator.getLastKnownPosition(
            forceAndroidLocationManager: true,
          );
        }
      }
    }

    if (position == null) {
      throw Exception('Impossible de récupérer la position GPS actuelle.');
    }

    return (latitude: position.latitude, longitude: position.longitude);
  }
}
