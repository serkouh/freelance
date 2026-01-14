import 'package:followup/app/Constants/constants.dart';

class User {
  bool? status;
  String? message;
  String? token;
  UserInfo? user;

  User({this.status, this.message, this.token, this.user});

  User.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    token = json['token'];
    user = json['user'] != null ? UserInfo?.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    data['token'] = token;
    if (user != null) {
      data['user'] = user?.toJson();
    }
    return data;
  }
}

class UserInfo {
  int? id;
  String? matricule;
  String? name;
  String? image;
  int? idRole;
  String? email;
  dynamic emailVerifiedAt;
  String? originalPassword;
  String? createdAt;
  String? updatedAt;

  UserInfo({this.id, this.matricule, this.name, this.image, this.idRole, this.email, this.emailVerifiedAt, this.originalPassword, this.createdAt, this.updatedAt});

  UserInfo.fromJson(Map<String, dynamic> json) {
    bool isNull(val) => val == null || (val is String) ? val.toString().isEmpty : false;
    id = json['id'];
    matricule = json['Matricule'];

    if (!isNull(json['Image'])) {
      if (!json['Image'].toString().contains(Constants.baseUrlFinal)) {
        image = "${Constants.baseUrlFinal}\\${json['Image']}";
      } else {
        image = json['Image'];
      }
    }

    name = json['name'];
    idRole = json['id_role'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    originalPassword = json['original_password'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['Matricule'] = matricule;
    data['name'] = name;
    data['Image'] = image;
    data['id_role'] = idRole;
    data['email'] = email;
    data['email_verified_at'] = emailVerifiedAt;
    data['original_password'] = originalPassword;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
