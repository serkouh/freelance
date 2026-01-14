import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Provider/auth_provider.dart';
import 'package:http/src/response.dart' as res;

import '../models/User.dart';
import '../models/user_login_model.dart';
import '../models/user_model.dart';

class AuthRepository {
  late AuthApiProvider _userApiProvider;

  AuthRepository() {
    _userApiProvider = Get.put(AuthApiProvider());
  }
  
  Future<User> login( String email, String password,) {
    return _userApiProvider.userLogin(
       email,  password, );
  }

  Future<int> addUser(String? name,String? phone) {
    return _userApiProvider.addUser(name, phone);
  }
Future<int?> editUser( UserModel user) {
    return _userApiProvider.editUser(user);
  }

  Future<int?> changeIageUser(image) {
    return _userApiProvider.changeIageUser(image);
  }
  Future<UserData> getUserInfo() {
    return _userApiProvider.userinfo();
  }

  void logout() {
    return _userApiProvider.logout();
  }

 

 
}
