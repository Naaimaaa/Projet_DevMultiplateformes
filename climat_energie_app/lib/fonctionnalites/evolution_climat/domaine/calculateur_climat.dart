class CalculateurClimat {
  // calcule la moyenne des temperatures entre deux annees
  static double? calculerMoyenne(
    Map<int, double> temperatures,
    int anneeDebut,
    int anneeFin,
  ) {
    double somme = 0;
    int compteur = 0;

    for (int annee = anneeDebut; annee <= anneeFin; annee++) {
      if (temperatures.containsKey(annee)) {
        somme += temperatures[annee]!;
        compteur++;
      }
    }

    // vérification du nombre d'années
    if (compteur != anneeFin - anneeDebut + 1 || compteur == 0) {
      return null;
    }

    return somme / compteur;
  }
}
