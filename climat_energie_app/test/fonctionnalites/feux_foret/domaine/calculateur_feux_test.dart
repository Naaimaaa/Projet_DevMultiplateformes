import 'package:flutter_test/flutter_test.dart';

import 'package:climat_energie_app/fonctionnalites/feux_foret/modeles/detection_feu.dart';
import 'package:climat_energie_app/fonctionnalites/feux_foret/domaine/calculateur_feux.dart';

void main() {
  final List<DetectionFeu> detections = [
    DetectionFeu(latitude: 47.9, longitude: 1.9, date: DateTime(2026, 8, 1), frp: 12.0),
    DetectionFeu(latitude: 47.8, longitude: 1.8, date: DateTime(2026, 8, 1), frp: 25.0),
    DetectionFeu(latitude: 47.7, longitude: 1.7, date: DateTime(2026, 8, 2), frp: 10.0),
  ];

  test('Calcul du nombre de détections par jour', () {
    final compteur = CalculateurFeux.compterParJour(detections);
    expect(compteur[DateTime(2026, 8, 1)], 2);
    expect(compteur[DateTime(2026, 8, 2)], 1);
  });

  test('Recherche du jour le plus actif', () {
    final compteur = CalculateurFeux.compterParJour(detections);
    final resultat = CalculateurFeux.jourPlusActif(compteur);
    expect(resultat, DateTime(2026, 8, 1));
  });

  test('Recherche du FRP maximal', () {
    final resultat = CalculateurFeux.frpMaximal(detections);
    expect(resultat, 25.0);
  });

  test('Nombre de détections par jour avec une liste vide', () {
    final resultat = CalculateurFeux.compterParJour([]);
    expect(resultat, isEmpty);
  });

  test('Recherche du jour le plus actif sans détection', () {
    final resultat = CalculateurFeux.jourPlusActif({});
    expect(resultat, isNull);
  });

  test('Recherche du FRP maximal avec une liste vide', () {
    final resultat = CalculateurFeux.frpMaximal([]);
    expect(resultat, isNull);
  });

}