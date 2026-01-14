// To parse this JSON data, do
//
//     final colierInfo = colierInfoFromJson(jsonString);

import 'dart:convert';

ColierInfo colierInfoFromJson(String str) => ColierInfo.fromJson(json.decode(str));

String colierInfoToJson(ColierInfo data) => json.encode(data.toJson());

class ColierInfo {
  String? reference;
  String? designation;
  int? qteUnitaire;
  int? quantiteDisponible;
  String? Fournisseur;
  int? idFournisseur;
  String? prix;
  DateTime? createdAt;
  DateTime? updatedAt;

  ColierInfo({
    this.reference,
    this.designation,
    this.qteUnitaire,
    this.quantiteDisponible,
    this.Fournisseur,
    this.idFournisseur,
    this.prix,
    // this.createdAt,
    // this.updatedAt,
  });

  factory ColierInfo.fromJson(Map<String, dynamic> json) => ColierInfo(
        reference: json["Reference"],
        designation: json["Designation"],
        quantiteDisponible: json["Qte_Disponible"],
        qteUnitaire: json["Qte_Unitaire"],
        Fournisseur: json["Fournisseur"],
        idFournisseur: json["id_Fournisseur"],
        prix: json["Prix"],
        // createdAt: DateTime.parse(json["created_at"]),
        // updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "Reference": reference,
        "Designation": designation,
        "Qte_Disponible": quantiteDisponible,
        "Qte_Unitaire": qteUnitaire,
        "Fournisseur": Fournisseur,
        "id_Fournisseur": idFournisseur,
        "Prix": prix,
        // "created_at": createdAt!.toIso8601String(),
        // "updated_at": updatedAt!.toIso8601String(),
      };

  @override
  String toString() {
    return "Avaialbe quantity: $quantiteDisponible";
  }
}
