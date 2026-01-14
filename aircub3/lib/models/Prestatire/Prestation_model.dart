class Prestation_model {
  final String disponibilite;
  final String titre;
  final String description;
  final String categorie;
  final String villes;
  final String status;
  final String creeA;
  final String action;

  Prestation_model({
    required this.disponibilite,
    required this.titre,
    required this.description,
    required this.categorie,
    required this.villes,
    required this.status,
    required this.creeA,
    required this.action,
  });

  // Example data
  static List<Prestation_model> data = [
    Prestation_model(
      disponibilite: 'Available',
      titre: 'Product XYZ',
      description: 'Product description goes here.',
      categorie: 'Electronics',
      villes: 'City ABC',
      status: 'Active',
      creeA: '2024-01-01',
      action: 'Edit',
    ),
    // Add more data as needed...
  ];
}
