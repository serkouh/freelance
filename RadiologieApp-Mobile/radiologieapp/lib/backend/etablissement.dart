class Etablissement {
  final int id;
  final String nom;
  final String telephone;
  final String adresse;
  final int regionId;
  final DateTime createdAt;
  final DateTime updatedAt;
  bool selected;
  double latitude;
  double lontitude;
  Etablissement({
    required this.id,
    required this.nom,
    required this.telephone,
    required this.adresse,
    required this.regionId,
    required this.createdAt,
    required this.updatedAt,
    required this.selected,
    required this.latitude,
    required this.lontitude,
  });

  factory Etablissement.fromJson(Map<String, dynamic> json) {
    return Etablissement(
        id: json['id'],
        nom: json['nom'],
        telephone: json['telephone'],
        adresse: json['adresse'],
        regionId: json['RegionId'],
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
        latitude: double.parse(json['Latitude']),
        lontitude: double.parse(json['Longitude']),
        selected: false);
  }
}

class ContractType {
  final int id;
  final String name;
  final String? variables;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ContractType({
    required this.id,
    required this.name,
    this.variables,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ContractType.fromJson(Map<String, dynamic> json) {
    return ContractType(
      id: json['id'],
      name: json['Name'],
      variables: json['variables'],
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
