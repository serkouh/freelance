// To parse this JSON data, do
//
//     final payement = payementFromJson(jsonString);

import 'dart:convert';

Payement payementFromJson(String str) => Payement.fromJson(json.decode(str));

String payementToJson(Payement data) => json.encode(data.toJson());

class Payement {
    int? id;
    String? modePayFr;
    String? modePayAr;
    DateTime? createdAt;
    DateTime? updatedAt;

    Payement({
        this.id,
        this.modePayFr,
        this.modePayAr,
        this.createdAt,
        this.updatedAt,
    });

    factory Payement.fromJson(Map<String, dynamic> json) => Payement(
        id: json["id"],
        modePayFr: json["mode_pay_fr"],
        modePayAr: json["mode_pay_ar"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "mode_pay_fr": modePayFr,
        "mode_pay_ar": modePayAr,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
    };
}
