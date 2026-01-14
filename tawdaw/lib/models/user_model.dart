

class Users {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
  String? birthDate;
  String? address;
  String? city;
  String? zipCode;
  bool? isDeleted;
  bool? isActive;
  String? createdAt;
  String? userId;
  String? roleId;
  String? agencyId;
  Role? role;
  String? photo;

  Users(
      {this.id,
        this.firstName,
        this.lastName,
        this.email,
        this.phone,
        this.birthDate,
        this.address,
        this.city,
        this.zipCode,
        this.isDeleted,
        this.isActive,
        this.createdAt,
        this.userId,
        this.roleId,
        this.agencyId,
        this.photo,
        this.role});

  Users.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
    phone = json['phone'];
    birthDate = json['birthDate'];
    address = json['address'];
    city = json['city'];
    zipCode = json['zipCode'];
    isDeleted = json['isDeleted'];
    isActive = json['isActive'];
    createdAt = json['createdAt'];
    userId = json['userId'];
    roleId = json['roleId'];
    agencyId = json['agencyId'];
    role = json['role'] != null ? Role.fromJson(json['role']) : null;
    photo = json['photo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['email'] = email;
    data['phone'] = phone;
    data['birthDate'] = birthDate;
    data['address'] = address;
    data['city'] = city;
    data['zipCode'] = zipCode;
    data['isDeleted'] = isDeleted;
    data['isActive'] = isActive;
    data['createdAt'] = createdAt;
    data['userId'] = userId;
    data['roleId'] = roleId;
    data['agencyId'] = agencyId;
    data['photo'] = photo;
    if (role != null) {
      data['role'] = role!.toJson();
    }
    return data;
  }
}

class Role {
  String? id;
  String? name;
  bool? isDeleted;
  String? agencyId;
  String? createdAt;

  Role({this.id, this.name, this.isDeleted, this.agencyId, this.createdAt});

  Role.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    isDeleted = json['isDeleted'];
    agencyId = json['agencyId'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['isDeleted'] = isDeleted;
    data['agencyId'] = agencyId;
    data['createdAt'] = createdAt;
    return data;
  }
}
