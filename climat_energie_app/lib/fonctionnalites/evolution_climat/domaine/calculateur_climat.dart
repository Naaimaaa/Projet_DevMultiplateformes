class CalculateurClimat {
  static double? calculerMoyenne(Map<int, double> temperatures, int anneeDebut, int anneeFin) {
    double somme = 0;
    int compteur = 0;

    for (int annee = anneeDebut; annee <= anneeFin; annee++) {
      somme += temperatures[annee];
      compteur++;
    }
    return somme / compteur;
  }
}