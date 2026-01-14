// To parse this JSON data, do
//
//     final promotedProducts = promotedProductsFromJson(jsonString);

import 'dart:convert';

import 'Products.dart';

PromotedProducts promotedProductsFromJson(String str) => PromotedProducts.fromJson(json.decode(str));

String promotedProductsToJson(PromotedProducts data) => json.encode(data.toJson());

class PromotedProducts {
    int? id;
    String? productId;
    dynamic? createdAt;
    dynamic? updatedAt;
    Product? product;

    PromotedProducts({
        this.id,
        this.productId,
        this.createdAt,
        this.updatedAt,
        this.product,
    });

    factory PromotedProducts.fromJson(Map<String, dynamic> json) => PromotedProducts(
        id: json["id"],
        productId: json["product_id"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        product: Product.fromJson(json["product"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "product_id": productId,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "product": product!.toJson(),
    };
}


class Media {
    int? id;
    String? modelType;
    String? modelId;
    String? uuid;
    String? collectionName;
    String? name;
    String? fileName;
    String? mimeType;
    String? disk;
    String? conversionsDisk;
    String? size;
    List<dynamic>? manipulations;
    List<dynamic>? customProperties;
    List<dynamic>? generatedConversions;
    List<dynamic>? responsiveImages;
    String? orderColumn;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? originalUrl;
    String? previewUrl;

    Media({
        this.id,
        this.modelType,
        this.modelId,
        this.uuid,
        this.collectionName,
        this.name,
        this.fileName,
        this.mimeType,
        this.disk,
        this.conversionsDisk,
        this.size,
        this.manipulations,
        this.customProperties,
        this.generatedConversions,
        this.responsiveImages,
        this.orderColumn,
        this.createdAt,
        this.updatedAt,
        this.originalUrl,
        this.previewUrl,
    });

    factory Media.fromJson(Map<String, dynamic> json) => Media(
        id: json["id"],
        modelType: json["model_type"],
        modelId: json["model_id"],
        uuid: json["uuid"],
        collectionName: json["collection_name"],
        name: json["name"],
        fileName: json["file_name"],
        mimeType: json["mime_type"],
        disk: json["disk"],
        conversionsDisk: json["conversions_disk"],
        size: json["size"],
        manipulations: List<dynamic>.from(json["manipulations"].map((x) => x)),
        customProperties: List<dynamic>.from(json["custom_properties"].map((x) => x)),
        generatedConversions: List<dynamic>.from(json["generated_conversions"].map((x) => x)),
        responsiveImages: List<dynamic>.from(json["responsive_images"].map((x) => x)),
        orderColumn: json["order_column"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        originalUrl: json["original_url"],
        previewUrl: json["preview_url"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "model_type": modelType,
        "model_id": modelId,
        "uuid": uuid,
        "collection_name": collectionName,
        "name": name,
        "file_name": fileName,
        "mime_type": mimeType,
        "disk": disk,
        "conversions_disk": conversionsDisk,
        "size": size,
        "manipulations": List<dynamic>.from(manipulations!.map((x) => x)),
        "custom_properties": List<dynamic>.from(customProperties!.map((x) => x)),
        "generated_conversions": List<dynamic>.from(generatedConversions!.map((x) => x)),
        "responsive_images": List<dynamic>.from(responsiveImages!.map((x) => x)),
        "order_column": orderColumn,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
        "original_url": originalUrl,
        "preview_url": previewUrl,
    };
}

class ProductsWithPrice {
    int? id;
    dynamic? virtualPrice;
    String? reelPrice;
    String? productId;
    DateTime? createdAt;
    DateTime? updatedAt;

    ProductsWithPrice({
        this.id,
        this.virtualPrice,
        this.reelPrice,
        this.productId,
        this.createdAt,
        this.updatedAt,
    });

    factory ProductsWithPrice.fromJson(Map<String, dynamic> json) => ProductsWithPrice(
        id: json["id"],
        virtualPrice: json["virtual_price"],
        reelPrice: json["reel_price"],
        productId: json["product_id"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "virtual_price": virtualPrice,
        "reel_price": reelPrice,
        "product_id": productId,
        "created_at": createdAt!.toIso8601String(),
        "updated_at": updatedAt!.toIso8601String(),
    };
}
