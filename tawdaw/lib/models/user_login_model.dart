class User {
  int? code;
  String? message;
  String? token;
  UserData? userData;

  User({this.code, this.message, this.token, this.userData});

  User.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    message = json['message'];
    token = json['token'];
    userData = json['userData'] != null
        ? new UserData.fromJson(json['userData'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['message'] = this.message;
    data['token'] = this.token;
    if (this.userData != null) {
      data['userData'] = this.userData!.toJson();
    }
    return data;
  }
}

class UserData {
  int? id;
  String? name;
  String? email;
  String? emailVerifiedAt;
  String? createdAt;
  String? updatedAt;
  Buyer? buyer;
  dynamic seller;
  List<Roles>? roles;
  List<Permissions>? permissions;

  UserData(
      {this.id,
      this.name,
      this.email,
      this.emailVerifiedAt,
      this.createdAt,
      this.updatedAt,
      this.buyer,
      this.seller,
      this.roles,
      this.permissions});

  UserData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    buyer = json['buyer'] != null ? new Buyer.fromJson(json['buyer']) : null;
    seller = json['seller'];
    if (json['roles'] != null) {
      roles =  <Roles>[];
      json['roles'].forEach((v) {
        roles?.add(new Roles.fromJson(v));
      });
    }
    if (json['permissions'] != null) {
      permissions = <Permissions>[];
      json['permissions'].forEach((v) {
        permissions?.add( Permissions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.buyer != null) {
      data['buyer'] = this.buyer?.toJson();
    }
    data['seller'] = this.seller;
    if (this.roles != null) {
      data['roles'] = this.roles?.map((v) => v.toJson()).toList();
    }
    if (this.permissions != null) {
      data['permissions'] = this.permissions?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Buyer {
  int? id;
  String? phoneNumber;
  String? companyName;
  String? city;
  String? address;
  String? description;
  String? isActive;
  String? userId;
  List<Media>? media;
  String? createdAt;
  String? updatedAt;

  Buyer(
      {this.id,
      this.phoneNumber,
      this.companyName,
      this.city,
      this.address,
      this.description,
      this.isActive,
      this.userId, this.media,
      this.createdAt,
      this.updatedAt});

  Buyer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    phoneNumber = json['phone_number'];
    companyName = json['company_name'];
    city = json['city'];
    address = json['address'];
    description = json['description'];
    isActive = json['is_active'];
    userId = json['user_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at']; 
     media =   List<Media>.from(json["media"].map((x) => Media.fromJson(x)));
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['phone_number'] = this.phoneNumber;
    data['company_name'] = this.companyName;
    data['city'] = this.city;
    data['address'] = this.address;
    data['description'] = this.description;
    data['is_active'] = this.isActive;
    data['user_id'] = this.userId;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['media'] = this.media;
    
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
    data['id'] = this.id;
    data['name'] = this.name;
    data['guard_name'] = this.guardName;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.pivot != null) {
      data['pivot'] = this.pivot?.toJson();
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
    data['model_id'] = this.modelId;
    data['role_id'] = this.roleId;
    data['model_type'] = this.modelType;
    return data;
  }
}

class Permissions {
  int? id;
  String? name;
  String? guardName;
  String? createdAt;
  String? updatedAt;
  PermissionsPivot? pivot;

  Permissions(
      {this.id,
      this.name,
      this.guardName,
      this.createdAt,
      this.updatedAt,
      this.pivot});

  Permissions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    guardName = json['guard_name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    pivot = json['pivot'] != null ?  PermissionsPivot.fromJson(json['pivot']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['guard_name'] = this.guardName;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.pivot != null) {
      data['pivot'] = this.pivot?.toJson();
    }
    return data;
  }
}

class PermissionsPivot {
  String? modelId;
  String? permissionId;
  String? modelType;

  PermissionsPivot({this.modelId, this.permissionId, this.modelType});

  PermissionsPivot.fromJson(Map<String, dynamic> json) {
    modelId = json['model_id'];
    permissionId = json['permission_id'];
    modelType = json['model_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['model_id'] = this.modelId;
    data['permission_id'] = this.permissionId;
    data['model_type'] = this.modelType;
    return data;
  }
}
