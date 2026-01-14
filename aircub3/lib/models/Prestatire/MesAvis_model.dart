class MesAvis_model {
  final String Nom;
  final String Prestation;
  final String Commentaire;
  final String Action;

  MesAvis_model({
    required this.Nom,
    required this.Prestation,
    required this.Commentaire,
    required this.Action,
  });

  // Example data
  static List<MesAvis_model> data = [
    MesAvis_model(
      Nom: 'Nom',
      Prestation: 'John Doe',
      Commentaire: 'Order XYZ',
      Action: 'Pending',
    ),
    // Add more data as needed...
  ];
}
