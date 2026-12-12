import 'package:flutter_test/flutter_test.dart';
import 'package:climat_energie_app/fonctionnalites/evolution_climat/domaine/calculateur_climat.dart';

void main() {

  test('Calcul de la moyenne des températures', () {
    Map<int, double> temperatures = {1981: 10.0, 1982: 12.0, 1983: 14.0,};
    double? resultat = CalculateurClimat.calculerMoyenne(temperatures, 1981, 1983);
    expect(resultat, 12.0);
  });

  test('Calcul de la moyenne sur une seule année', () {
    Map<int, double> temperatures = {1981: 10.5};
    double? resultat = CalculateurClimat.calculerMoyenne(temperatures, 1981, 1981,);
    expect(resultat, 10.5);
  });

  test('Une année est manquante', () {
    Map<int, double> temperatures = {1981: 10.0, 1983: 14.0};
    double? resultat = CalculateurClimat.calculerMoyenne(temperatures, 1981, 1983,);
    expect(resultat, null);
  });

  test('Aucune température disponible', () {
    Map<int, double> temperatures = {};
    double? resultat = CalculateurClimat.calculerMoyenne(temperatures, 1981, 1990,);
    expect(resultat, null);
  });

}