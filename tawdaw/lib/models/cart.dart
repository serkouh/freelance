// To parse this JSON data, do
//
//     final cart = cartFromJson(jsonString);

import 'dart:convert';

import 'package:tawdaw/models/Products.dart';

List<Cart> cartFromJson(String str) =>
    List<Cart>.from(json.decode(str).map((x) => Cart.fromJson(x)));

String cartToJson(List<Cart> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Cart {
  int? id;
  String? qte;
  String? cartId;
  String? pricedProductId;
  DateTime? createdAt;
  DateTime? updatedAt;
  Productdetails? productdetails;

  Cart({
    this.id,
    this.qte,
    this.cartId,
    this.pricedProductId,
    this.createdAt,
    this.updatedAt,
    this.productdetails,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
        id: json["id"],
        qte: json["qte"],
        cartId: json["cart_id"],
        pricedProductId: json["priced_product_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        productdetails: Productdetails.fromJson(json["productdetails"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "qte": qte,
        "cart_id": cartId,
        "priced_product_id": pricedProductId,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
        "productdetails": productdetails!.toJson(),
      };
}

class Productdetails {
  int? id;
  String? virtualPrice;
  String? reelPrice;
  String? productId;
  DateTime? createdAt;
  DateTime? updatedAt;
  Products? product;

  Productdetails({
    this.id,
    this.virtualPrice,
    this.reelPrice,
    this.productId,
    this.createdAt,
    this.updatedAt,
    this.product,
  });

  factory Productdetails.fromJson(Map<String, dynamic> json) => Productdetails(
        id: json["id"],
        virtualPrice: json["virtual_price"],
        reelPrice: json["reel_price"],
        productId: json["product_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        product: Products.fromJson(json["product"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "virtual_price": virtualPrice,
        "reel_price": reelPrice,
        "product_id": productId,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
        "product": product!.toJson(),
      };
}

class Products {
  int? id;
  String? referenceTawdaw;
  String? referenceProduct;
  String? nameProduct;
  String? description;
  String? typePrice;
  String? qteStock;
  String? qteMinVente;
  String? creatorId;
  String? subCategoryId;
  dynamic brandId;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? status;
  List<Media>? media;

  Products({
    this.id,
    this.referenceTawdaw,
    this.referenceProduct,
    this.nameProduct,
    this.description,
    this.typePrice,
    this.qteStock,
    this.qteMinVente,
    this.creatorId,
    this.subCategoryId,
    this.brandId,
    this.createdAt,
    this.updatedAt,
    this.status,
    this.media,
  });

  factory Products.fromJson(Map<String, dynamic> json) => Products(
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
        media: List<Media>.from(json["media"].map((x) => Media.fromJson(x))),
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
        "media": List<dynamic>.from(media!.map((x) => x.toJson())),
      };
}

// class Media {
//   int? id;
//   String? modelType;
//   String? modelId;
//   String? uuid;
//   String? collectionName;
//   String? name;
//   String? fileName;
//   String? mimeType;
//   String? disk;
//   String? conversionsDisk;
//   String? size;
//   List<dynamic>? manipulations;
//   List<dynamic>? customProperties;
//   List<dynamic>? generatedConversions;
//   List<dynamic>? responsiveImages;
//   String? orderColumn;
//   DateTime? createdAt;
//   DateTime? updatedAt;
//   String? originalUrl;
//   String? previewUrl;

//   Media({
//     this.id,
//     this.modelType,
//     this.modelId,
//     this.uuid,
//     this.collectionName,
//     this.name,
//     this.fileName,
//     this.mimeType,
//     this.disk,
//     this.conversionsDisk,
//     this.size,
//     this.manipulations,
//     this.customProperties,
//     this.generatedConversions,
//     this.responsiveImages,
//     this.orderColumn,
//     this.createdAt,
//     this.updatedAt,
//     this.originalUrl,
//     this.previewUrl,
//   });

//   factory Media.fromJson(Map<String, dynamic> json) => Media(
//         id: json["id"],
//         modelType: json["model_type"],
//         modelId: json["model_id"],
//         uuid: json["uuid"],
//         collectionName: json["collection_name"],
//         name: json["name"],
//         fileName: json["file_name"],
//         mimeType: json["mime_type"],
//         disk: json["disk"],
//         conversionsDisk: json["conversions_disk"],
//         size: json["size"],
//         manipulations: List<dynamic>.from(json["manipulations"].map((x) => x)),
//         customProperties:
//             List<dynamic>.from(json["custom_properties"].map((x) => x)),
//         generatedConversions:
//             List<dynamic>.from(json["generated_conversions"].map((x) => x)),
//         responsiveImages:
//             List<dynamic>.from(json["responsive_images"].map((x) => x)),
//         orderColumn: json["order_column"],
//         createdAt: DateTime.parse(json["created_at"]),
//         updatedAt: DateTime.parse(json["updated_at"]),
//         originalUrl: json["original_url"],
//         previewUrl: json["preview_url"],
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "model_type": modelType,
//         "model_id": modelId,
//         "uuid": uuid,
//         "collection_name": collectionName,
//         "name": name,
//         "file_name": fileName,
//         "mime_type": mimeType,
//         "disk": disk,
//         "conversions_disk": conversionsDisk,
//         "size": size,
//         "manipulations": List<dynamic>.from(manipulations!.map((x) => x)),
//         "custom_properties":
//             List<dynamic>.from(customProperties!.map((x) => x)),
//         "generated_conversions":
//             List<dynamic>.from(generatedConversions!.map((x) => x)),
//         "responsive_images":
//             List<dynamic>.from(responsiveImages!.map((x) => x)),
//         "order_column": orderColumn,
//         "created_at": createdAt!.toIso8601String(),
//         "updated_at": updatedAt!.toIso8601String(),
//         "original_url": originalUrl,
//         "preview_url": previewUrl,
//       };
// }
