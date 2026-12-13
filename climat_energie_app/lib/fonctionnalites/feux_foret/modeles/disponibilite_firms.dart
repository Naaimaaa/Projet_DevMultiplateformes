// classe qui permet de stocker la période de disponibilité d'une source de données
class DisponibiliteFirms {
  final DateTime dateDebut;
  final DateTime dateFin;

  const DisponibiliteFirms({
    required this.dateDebut,
    required this.dateFin,
  });
}