import 'package:geolocator/geolocator.dart';

class ServiceLocalisation {
  /// Récupère la position GPS actuelle (latitude, longitude).
  /// Lève une Exception avec un message clair en français si impossible.
  Future<({double latitude, double longitude})> obtenirPositionActuelle() async {
    final serviceActive = await Geolocator.isLocationServiceEnabled();
    if (!serviceActive) {
      throw Exception(
        'La localisation est désactivée sur votre appareil.',
      );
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
        'Permission de localisation bloquée dans les paramètres du téléphone.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );

    return (latitude: position.latitude, longitude: position.longitude);
  }
}
