// To parse this JSON data, do
//
//     final stockInfo = stockInfoFromJson(jsonString);

import 'dart:convert';

import 'package:get/get.dart';

StockInfo stockInfoFromJson(String str) => StockInfo.fromJson(json.decode(str));

String stockInfoToJson(StockInfo data) => json.encode(data.toJson());

class StockInfo {
  String? referenceColie;
  String? createdat;
  int? quantiteDisponible;
  String? chiffreDAffaire;

  StockInfo({
    this.referenceColie,
    this.createdat,
    this.quantiteDisponible,
    this.chiffreDAffaire,
  });

  factory StockInfo.fromJson(Map<String, dynamic> json) {
    // Get.log('============---------------===================---------------');
    // print(json);
    // Get.log('============---------------===================---------------');
    return StockInfo(
      referenceColie: json["Reference_colie"],
      createdat: json["created_at"],
      quantiteDisponible: json["Quantite_Disponible"],
      chiffreDAffaire: json["Chiffre_d'affaire"],
    );
  }

  Map<String, dynamic> toJson() => {
        "Reference_colie": referenceColie,
        "created_at": createdat,
        "Quantite_Disponible": quantiteDisponible,
        "Chiffre_d'affaire": chiffreDAffaire,
      };
}
