import 'dart:convert';

Delivery deliveryFromJson(String str) => Delivery.fromJson(json.decode(str));

String deliveryToJson(Delivery data) => json.encode(data.toJson());

class Delivery {
    int? id;
    String? modeLivFr;
    String? modeLivAr;
    String? remark;
    DateTime? createdAt;
    DateTime? updatedAt;

    Delivery({
        this.id,
        this.modeLivFr,
        this.modeLivAr,
        this.remark,
        this.createdAt,
        this.updatedAt,
    });

    factory Delivery.fromJson(Map<String, dynamic> json) => Delivery(
        id: json["id"],
        modeLivFr: json["mode_liv_fr"],
        modeLivAr: json["mode_liv_ar"],
        remark: json["remark"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "mode_liv_fr": modeLivFr,
        "mode_liv_ar": modeLivAr,
        "remark": remark,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
    };
}