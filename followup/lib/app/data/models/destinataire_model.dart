class Destinataire {
  int? id;
  String? email;
  String? name;
  String? telephone;
  String? createdAt;
  String? updatedAt;

  Destinataire(
      {this.id,
      this.email,
      this.name,
      this.telephone,
      this.createdAt,
      this.updatedAt});

  Destinataire.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    name = json['name'];
    telephone = json['Telephone'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['email'] = email;
    data['name'] = name;
    data['Telephone'] = telephone;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
