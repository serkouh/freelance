class Buyer {
  Buyer({
      this.id, 
      this.name, 
      this.lastName, 
      this.birthDate, 
      this.address, 
      this.email, 
      this.phone, 
      this.phonePro, 
      this.socialReason, 
      this.nationalId, 
      this.driveId, 
      this.nationalIdPhoto, 
      this.driveIdPhoto, 
      this.driveIdDeliveredDate, 
      this.driveIdDeliveredAt, 
      this.isDeleted, 
      this.isDriverPayer, 
      this.createdAt, 
      this.agencyId, 
      this.bookingId,});

  Buyer.fromJson(dynamic json) {
    id = json['id'];
    name = json['name'];
    lastName = json['lastName'];
    birthDate = json['birthDate'];
    address = json['address'];
    email = json['email'];
    phone = json['phone'];
    phonePro = json['phonePro'];
    socialReason = json['socialReason'];
    nationalId = json['nationalId'];
    driveId = json['driveId'];
    nationalIdPhoto = json['nationalIdPhoto'];
    driveIdPhoto = json['driveIdPhoto'];
    driveIdDeliveredDate = json['driveIdDeliveredDate'];
    driveIdDeliveredAt = json['driveIdDeliveredAt'];
    isDeleted = json['isDeleted'];
    isDriverPayer = json['isDriverPayer'];
    createdAt = json['createdAt'];
    agencyId = json['agencyId'];
    bookingId = json['bookingId'];
  }
  String? id;
  String? name;
  String? lastName;
  String? birthDate;
  String? address;
  String? email;
  String? phone;
  String? phonePro;
  String? socialReason;
  String? nationalId;
  String? driveId;
  String? nationalIdPhoto;
  String? driveIdPhoto;
  String? driveIdDeliveredDate;
  String? driveIdDeliveredAt;
  bool? isDeleted;
  bool? isDriverPayer;
  String? createdAt;
  String? agencyId;
  String? bookingId;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['name'] = name;
    map['lastName'] = lastName;
    map['birthDate'] = birthDate;
    map['address'] = address;
    map['email'] = email;
    map['phone'] = phone;
    map['phonePro'] = phonePro;
    map['socialReason'] = socialReason;
    map['nationalId'] = nationalId;
    map['driveId'] = driveId;
    map['nationalIdPhoto'] = nationalIdPhoto;
    map['driveIdPhoto'] = driveIdPhoto;
    map['driveIdDeliveredDate'] = driveIdDeliveredDate;
    map['driveIdDeliveredAt'] = driveIdDeliveredAt;
    map['isDeleted'] = isDeleted;
    map['isDriverPayer'] = isDriverPayer;
    map['createdAt'] = createdAt;
    map['agencyId'] = agencyId;
    map['bookingId'] = bookingId;
    return map;
  }

}