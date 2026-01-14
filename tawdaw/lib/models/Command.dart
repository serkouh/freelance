import 'package:meta/meta.dart';
import 'dart:convert';

import 'Products.dart';

class Command {
    final int? id;
    final String? price;
    final DateTime? dateCmd;
    final String? buyerId;
    final String? paymentModeId;
    final String? deliveryModeId;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final List<CmdProduct>? cmdProducts;

    Command({
         this.id,
         this.price,
         this.dateCmd,
         this.buyerId,
         this.paymentModeId,
         this.deliveryModeId,
         this.createdAt,
         this.updatedAt,
         this.cmdProducts,
    });

    // factory Command.fromRawJson(String str) => Command.fromJson(json.decode(str));

    // String toRawJson() => json.encode(toJson());

    factory Command.fromJson(Map<String, dynamic> json) => Command(
        id: json["id"],
        price: json["price"],
        dateCmd: DateTime.parse(json["date_cmd"]),
        buyerId: json["buyer_id"],
        paymentModeId: json["payment_mode_id"],
        deliveryModeId: json["delivery_mode_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        cmdProducts: List<CmdProduct>.from(json["cmd_products"].map((x) => CmdProduct.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "price": price,
        "date_cmd": dateCmd!.toIso8601String(),
        "buyer_id": buyerId,
        "payment_mode_id": paymentModeId,
        "delivery_mode_id": deliveryModeId,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
        "cmd_products": List<dynamic>.from(cmdProducts!.map((x) => x.toJson())),
    };
}

class CmdProduct {
    final int? id;
    final String? qteCmd;
    final String? commandId;
    final String? productId;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final Product? product;

    CmdProduct({
        required this.id,
        required this.qteCmd,
        required this.commandId,
        required this.productId,
        required this.createdAt,
        required this.updatedAt,
        required this.product,
    });

    // factory CmdProduct.fromRawJson(String str) => CmdProduct.fromJson(json.decode(str));

    // String toRawJson() => json.encode(toJson());

    factory CmdProduct.fromJson(Map<String, dynamic> json) => CmdProduct(
        id: json["id"],
        qteCmd: json["qte_cmd"],
        commandId: json["command_id"],
        productId: json["product_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        product: Product.fromJson(json["product"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "qte_cmd": qteCmd,
        "command_id": commandId,
        "product_id": productId,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
        "product": product!.toJson(),
    };
}

class Product {
    final int? id;
    final String? referenceTawdaw;
    final String? referenceProduct;
    final String? nameProduct;
    final String? description;
    final String? typePrice;
    final String? qteStock;
    final dynamic? qteMinVente;
    final String? creatorId;
    final String? subCategoryId;
    final dynamic? brandId;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final String? status;

    Product({
        required this.id,
        required this.referenceTawdaw,
        required this.referenceProduct,
        required this.nameProduct,
        required this.description,
        required this.typePrice,
        required this.qteStock,
        required this.qteMinVente,
        required this.creatorId,
        required this.subCategoryId,
        required this.brandId,
        required this.createdAt,
        required this.updatedAt,
        required this.status,
    });

    factory Product.fromRawJson(String str) => Product.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json["id"],
        referenceTawdaw: json["reference_tawdaw"],
        referenceProduct: json["reference_product"],
        nameProduct: json["name_product"],
        description: json["description"],
        typePrice: json["type_price"],
        qteStock: json["qte_stock"],
        qteMinVente: json["qte_min_vente"],
        creatorId: json["creator_id"],
        subCategoryId: json["sub_category_id"],
        brandId: json["brand_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "reference_tawdaw": referenceTawdaw,
        "reference_product": referenceProduct,
        "name_product": nameProduct,
        "description": description,
        "type_price": typePrice,
        "qte_stock": qteStock,
        "qte_min_vente": qteMinVente,
        "creator_id": creatorId,
        "sub_category_id": subCategoryId,
        "brand_id": brandId,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
        "status": status,
    };
}
