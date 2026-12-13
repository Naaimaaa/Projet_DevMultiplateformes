import 'dart:math';

import '../../../socle/modeles/lieu.dart';

class ServiceFirms {
  static const double distanceKm = 50;

  String construireRectangle(Lieu lieu) {
    double latitude = lieu.latitude;
    double longitude = lieu.longitude;

    double ecartLatitude = distanceKm / 111.32;

    double latitudeRadians = latitude * pi / 180;
    double ecartLongitude = distanceKm / (111.32 * cos(latitudeRadians));

    double ouest = longitude - ecartLongitude;
    double sud = latitude - ecartLatitude;
    double est = longitude + ecartLongitude;
    double nord = latitude + ecartLatitude;

    return '$ouest,$sud,$est,$nord';
  }
}