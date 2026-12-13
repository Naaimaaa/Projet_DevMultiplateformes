import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:climat_energie_app/fonctionnalites/feux_foret/services/service_nasa_firms.dart';
import 'package:climat_energie_app/socle/modeles/lieu.dart';
import 'package:climat_energie_app/socle/constantes/constantes_api.dart';

void main() {
  test('Récupération des disponibilités', () async {
    final client = MockClient((requete) async {
      return http.Response(
        'data_id,min_date,max_date\n'
        'VIIRS_NOAA20_SP,2018-04-01,2026-08-31\n'
        'VIIRS_NOAA20_NRT,2026-09-01,2026-12-13\n'
        'MODIS_NRT,2026-09-01,2026-12-13',
        200,
      );
    });

    final service = ServiceNasaFirms(clientHttp: client);

    final resultat = await service.recupererDisponibilites('cle_test');

    expect(resultat.length, 2);

    expect(resultat[ConstantesApi.sourceCapteurFirmsSP]!.dateFin, DateTime(2026, 8, 31));

    expect(resultat[ConstantesApi.sourceCapteurFirmsNRT]!.dateDebut, DateTime(2026, 9, 1));
  });

  test('Lecture du CSV des détections', () {
    final service = ServiceNasaFirms();

    final String csv =
        'latitude,longitude,acq_date,frp\n'
        '47.9,1.9,2026-08-01,25.0\n'
        '47.8,1.8,2026-08-02,12.0';

    final resultat = service.lireCsvDetections(csv);

    expect(resultat.length, 2);
    expect(resultat[0].latitude, 47.9);
    expect(resultat[0].longitude, 1.9);
    expect(resultat[0].date, DateTime(2026, 8, 1));
    expect(resultat[0].frp, 25.0);
  });
}