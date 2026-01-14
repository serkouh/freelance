import 'marks.dart';

class Product {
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
  int? brandId;
  String? createdAt;
  String? updatedAt;
  String? status;
  List<dynamic>? characteristics;
  List<dynamic>? productCharacteristics;
  SubCategory? subCategory;
  Creator? creator;
  Brands? brand;
  ProductsWithPrice? productsWithPrice;
  List<Media>? media;
  Product(
      {this.id,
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
      this.characteristics,
      this.productCharacteristics,
      this.subCategory,
      this.creator,
      this.brand,
      this.productsWithPrice,
       this.media
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    referenceTawdaw = json['reference_tawdaw'];
    referenceProduct = json['reference_product'];
    nameProduct = json['name_product'];
    description = json['description'];
    typePrice = json['type_price'];
    qteStock = json['qte_stock'];
    qteMinVente = json['qte_min_vente'];
    creatorId = json['creator_id'];
    subCategoryId = json['sub_category_id'];
    brandId = json['brand_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    status = json['status'];
    subCategory = json['sub_category'] != null
        ? new SubCategory.fromJson(json['sub_category'])
        : null;
    creator =
        json['creator'] != null ? new Creator.fromJson(json['creator']) : null;
    brand = json['brand']!= null ? new Brands.fromJson(json['creator']) : null;
    productsWithPrice = json['products_with_price'] != null
        ? new ProductsWithPrice.fromJson(json['products_with_price'])
        : null;
         if (json['media'] != null) {
      media = <Media>[];
      json['media'].forEach((v) {
        media!.add(new Media.fromJson(v));
      });
    }
 
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['reference_tawdaw'] = referenceTawdaw;
    data['reference_product'] = referenceProduct;
    data['name_product'] = nameProduct;
    data['description'] = description;
    data['type_price'] = typePrice;
    data['qte_stock'] = qteStock;
    data['qte_min_vente'] = qteMinVente;
    data['creator_id'] = creatorId;
    data['sub_category_id'] = subCategoryId;
    data['brand_id'] = brandId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['status'] = status;
    if (characteristics != null) {
      data['characteristics'] =
          characteristics!.map((v) => v.toJson()).toList();
    }
    if (productCharacteristics != null) {
      data['product_characteristics'] =
          productCharacteristics!.map((v) => v.toJson()).toList();
    }
    if (subCategory != null) {
      data['sub_category'] = subCategory!.toJson();
    }
    if (creator != null) {
      data['creator'] = creator!.toJson();
    }
    data['brand'] = brand;
    if (productsWithPrice != null) {
      data['products_with_price'] = productsWithPrice!.toJson();
    }
     if (this.media != null) {
      data['media'] = this.media!.map((v) => v.toJson()).toList();
    }
   
    return data;
  }
}

class SubCategory {
  int? id;
  String? nameScatFr;
  String? nameScatAr;
  String? categoryId;
  String? createdAt;
  String? updatedAt;
  Category? category;

  SubCategory(
      {this.id,
      this.nameScatFr,
      this.nameScatAr,
      this.categoryId,
      this.createdAt,
      this.updatedAt,
      this.category});

  SubCategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nameScatFr = json['name_scat_fr'];
    nameScatAr = json['name_scat_ar'];
    categoryId = json['category_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    category = json['category'] != null
        ? new Category.fromJson(json['category'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['name_scat_fr'] = nameScatFr;
    data['name_scat_ar'] = nameScatAr;
    data['category_id'] = categoryId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (category != null) {
      data['category'] = category!.toJson();
    }
    return data;
  }
}

class Category {
  int? id;
  String? nameCatFr;
  String? nameCatAr;
  String? createdAt;
  String? updatedAt;

  Category(
      {this.id,
      this.nameCatFr,
      this.nameCatAr,
      this.createdAt,
      this.updatedAt});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nameCatFr = json['name_cat_fr'];
    nameCatAr = json['name_cat_ar'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['name_cat_fr'] = nameCatFr;
    data['name_cat_ar'] = nameCatAr;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Creator {
  int? id;
  String? name;
  String? email;
  String? emailVerifiedAt;
  String? createdAt;
  String? updatedAt;
  List<Roles>? roles;

  Creator(
      {this.id,
      this.name,
      this.email,
      this.emailVerifiedAt,
      this.createdAt,
      this.updatedAt,
      this.roles});

  Creator.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['roles'] != null) {
      roles = <Roles>[];
      json['roles'].forEach((v) {
        roles!.add(new Roles.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['email_verified_at'] = emailVerifiedAt;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (roles != null) {
      data['roles'] = roles!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Roles {
  int? id;
  String? name;
  String? guardName;
  String? createdAt;
  String? updatedAt;
  Pivot? pivot;

  Roles(
      {this.id,
      this.name,
      this.guardName,
      this.createdAt,
      this.updatedAt,
      this.pivot});

  Roles.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    guardName = json['guard_name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    pivot = json['pivot'] != null ? new Pivot.fromJson(json['pivot']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
    data['guard_name'] = guardName;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (pivot != null) {
      data['pivot'] = pivot!.toJson();
    }
    return data;
  }
}

class Pivot {
  String? modelId;
  String? roleId;
  String? modelType;

  Pivot({this.modelId, this.roleId, this.modelType});

  Pivot.fromJson(Map<String, dynamic> json) {
    modelId = json['model_id'];
    roleId = json['role_id'];
    modelType = json['model_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['model_id'] = modelId;
    data['role_id'] = roleId;
    data['model_type'] = modelType;
    return data;
  }
}

class ProductsWithPrice {
  int? id;
  String? virtualPrice;
  String? reelPrice;
  String? productId;
  String? createdAt;
  String? updatedAt;

  ProductsWithPrice(
      {this.id,
      this.virtualPrice,
      this.reelPrice,
      this.productId,
      this.createdAt,
      this.updatedAt});

  ProductsWithPrice.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    virtualPrice = json['virtual_price'];
    reelPrice = json['reel_price'];
    productId = json['product_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['virtual_price'] = virtualPrice;
    data['reel_price'] = reelPrice;
    data['product_id'] = productId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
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
  List<Null>? manipulations;
  List<Null>? customProperties;
  List<Null>? generatedConversions;
  List<Null>? responsiveImages;
  String? orderColumn;
  String? createdAt;
  String? updatedAt;
  String? originalUrl;
  String? previewUrl;

  Media(
      {this.id,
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
      this.previewUrl});

  Media.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    modelType = json['model_type'];
    modelId = json['model_id'];
    uuid = json['uuid'];
    collectionName = json['collection_name'];
    name = json['name'];
    fileName = json['file_name'];
    mimeType = json['mime_type'];
    disk = json['disk'];
    conversionsDisk = json['conversions_disk'];
    size = json['size'];
    if (json['manipulations'] != null) {
     
    }
   
   
    orderColumn = json['order_column'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    originalUrl = json['original_url'];
    previewUrl = json['preview_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['model_type'] = this.modelType;
    data['model_id'] = this.modelId;
    data['uuid'] = this.uuid;
    data['collection_name'] = this.collectionName;
    data['name'] = this.name;
    data['file_name'] = this.fileName;
    data['mime_type'] = this.mimeType;
    data['disk'] = this.disk;
    data['conversions_disk'] = this.conversionsDisk;
    data['size'] = this.size;
   
    data['order_column'] = this.orderColumn;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['original_url'] = this.originalUrl;
    data['preview_url'] = this.previewUrl;
    return data;
  }
}