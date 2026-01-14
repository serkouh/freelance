class ChatRoom {
  String? roomNumber;
  int? fromUser;
  int? toUser;
  User? user;
  bool? isAdmin;
  UserFrom? userFrom;

  ChatRoom({this.roomNumber, this.fromUser, this.toUser, this.user, this.userFrom, this.isAdmin = false});

  ChatRoom.fromJson(Map<String, dynamic> json) {
    roomNumber = json['room_number'].toString();
    fromUser = json['from_user'];
    isAdmin = json['from_user'] == 1;
    toUser = json['to_user'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    userFrom = json['user_from'] != null ? new UserFrom.fromJson(json['user_from']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['room_number'] = this.roomNumber;
    data['from_user'] = this.fromUser;
    data['to_user'] = this.toUser;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    if (this.userFrom != null) {
      data['user_from'] = this.userFrom!.toJson();
    }
    return data;
  }
}

class User {
  int? id;
  String? name;
  String? role;
  String? phoneNumber;
  String? email;
  String? emailVerifiedAt;
  String? createdAt;
  String? updatedAt;
  String? subscription;
  Null? belongsToSpaOwner;
  int? enabled;

  User({this.id, this.name, this.role, this.phoneNumber, this.email, this.emailVerifiedAt, this.createdAt, this.updatedAt, this.subscription, this.belongsToSpaOwner, this.enabled});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    role = json['role'];
    phoneNumber = json['phone_number'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    subscription = json['subscription'];
    belongsToSpaOwner = json['belongsToSpaOwner'];
    enabled = json['enabled'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['role'] = this.role;
    data['phone_number'] = this.phoneNumber;
    data['email'] = this.email;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['subscription'] = this.subscription;
    data['belongsToSpaOwner'] = this.belongsToSpaOwner;
    data['enabled'] = this.enabled;
    return data;
  }
}

class UserFrom {
  int? id;
  String? name;
  String? role;
  String? phoneNumber;
  String? email;
  String? emailVerifiedAt;
  String? createdAt;
  String? updatedAt;
  String? subscription;
  String? belongsToSpaOwner;
  int? enabled;

  UserFrom({this.id, this.name, this.role, this.phoneNumber, this.email, this.emailVerifiedAt, this.createdAt, this.updatedAt, this.subscription, this.belongsToSpaOwner, this.enabled});

  UserFrom.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    role = json['role'];
    phoneNumber = json['phone_number'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    subscription = json['subscription'];
    belongsToSpaOwner = json['belongsToSpaOwner'];
    enabled = json['enabled'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['role'] = this.role;
    data['phone_number'] = this.phoneNumber;
    data['email'] = this.email;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['subscription'] = this.subscription;
    data['belongsToSpaOwner'] = this.belongsToSpaOwner;
    data['enabled'] = this.enabled;
    return data;
  }
}
