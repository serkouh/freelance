class Fournisseur {
  int id;
  String name;
  String? email;
  String? telephone;
  DateTime? createdAt;
  DateTime? updatedAt;

  Fournisseur({
    required this.id,
    required this.name,
    this.email,
    this.telephone,
    this.createdAt,
    this.updatedAt,
  });

  factory Fournisseur.fromJson(Map<String, dynamic> json) {
    return Fournisseur(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      telephone: json['Telephone'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
