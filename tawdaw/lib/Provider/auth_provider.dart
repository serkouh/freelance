// ignore_for_file: file_names, avoid_print

import 'dart:convert';
import 'package:dio/dio.dart' as dioPack;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawdaw/screens/buyer/bottom_navigation_bar.dart';
import '../Constants/constants.dart';
import '../Routes/app_routes.dart';
import '../models/User.dart';
import '../models/user_login_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/utils.dart';
import 'dio_client.dart';

class AuthApiProvider extends GetxService {
  DioClient? _httpClient;
  var userinLocal = Get.find<AuthService>().user;
  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
  late GetStorage _box;

  AuthApiProvider() {
    _box = new GetStorage();

    baseUrl = Constants.baseUrl;
    _httpClient = DioClient(this.baseUrl, dioPack.Dio());
  }
  final dio = dioPack.Dio();

  Future<AuthApiProvider> init() async {
    _optionsNetwork = _httpClient?.optionsNetwork;
    _optionsCache = _httpClient?.optionsCache;
    return this;
  }

  Future<User> userLogin(
    String email,
    String password,
  ) async {
    dioPack.Response response;
    response = await _httpClient!.postUri(
      Uri.parse(Constants.baseUrlFinal + Constants.login),
      options: _optionsNetwork,
      data: {
        "email": email,
        "password": password,
      },
    );
    print("///////////////////////////////////");
    print(response.statusMessage);
    print(response.data);
    print("///////////////////////////////////");

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        User user = User.fromJson(map);
        _box.write('current_user', user.toJson());
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setBool("isLoggedIn", true);
        prefs.setString("email", email);
        prefs.setString("password", password);

        userinLocal.value = user;
        Get.offAndToNamed(Routes.HOME);

        return user;
      } else {
        Get.showSnackbar(Utils.ErrorSnackBar(
            message: "Numéro de téléphone ou mot de passe incorrect".tr));
      }

      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);

      // Utils.updateConnectedUserLogin(user, check);
    }
    throw Exception('Something wrong try again'.tr);
  }

  Future<UserData> userinfo() async {
    dioPack.Response response;
    Map<String, String> header = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${Get.find<AuthService>().user.value.token}'
    };
    response = await _httpClient!.getUri(
      Uri.parse(Constants.baseUrlFinal + Constants.userInfo),
      options: dioPack.Options(headers: header),
    );
    Get.log(response.statusCode.toString());
    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        UserData userData = UserData.fromJson(map["userData"]);
        _box.write('user_info', userData);

        return _box.read("user_info");
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }
    throw Exception('Something wrong try again'.tr);
  }

  Future<int?> changeIageUser(
    userImage,
  ) async {
    Map<String, String> header = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${Get.find<AuthService>().apiToken}'
    };

    final body = jsonEncode({
      "email": Get.find<AuthService>().user.value.userData!.email,
      "name": Get.find<AuthService>().user.value.userData!.name,
      "phone_number":
          Get.find<AuthService>().user.value.userData!.buyer!.phoneNumber,
      "media_url": userImage
    });
    dioPack.Response response;

    var request =
        "${Constants.baseUrlFinal + Constants.editProfile}/${Get.find<AuthService>().user.value.userData!.id}";
    response = await _httpClient!
        .put(request, options: dioPack.Options(headers: header), data: body);
    // if (response.statusCode == 200) {
    //   var map = response.data;

    // }

    return response.statusCode;
  }

  Future<int?> editUser(UserModel user) async {
    Map<String, String> header = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${Get.find<AuthService>().apiToken}'
    };

    final body = jsonEncode({
      "email": user.email,
      "name": user.name,
      "phone_number": user.phoneNumber,
      "city": user.city,
      "address": user.address,
      "description": user.description,
      "company_name": user.companyName,
    });
    dioPack.Response response;

    var request =
        "${Constants.baseUrlFinal + Constants.editProfile}/${Get.find<AuthService>().user.value.userData!.id}";
    response = await _httpClient!
        .put(request, options: dioPack.Options(headers: header), data: body);
    if (response.statusCode == 200) {
      var map = response.data;
      // if (map["code"] == 200) {

      // } else {
      //   Get.showSnackbar(
      //       Utils.ErrorSnackBar(message: map["message"].toString()));
      // }

      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);

      // Utils.updateConnectedUserLogin(user, check);
    }
    // var map = response.data;
    //  User Editeduser = User.fromJson(map);
    //     _box.write('current_user', Editeduser.toJson());
    return response.statusCode;
  }

  Future<int> addUser(name, phone) async {
    final body = jsonEncode({
      "name": name,
      "phone_number": phone,
    });
    dioPack.Response response;
    var request = Uri.parse(Constants.baseUrlFinal + Constants.inscripBuyer);
    response = await _httpClient!.postUri(request, data: body);
    var statusCode = response.data["code"];
    if (response.statusCode == 402) {
      Map<String, dynamic> map = json.decode(response.data);
      Fluttertoast.showToast(
        msg: response.data,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.grey,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
    if (statusCode == 200) {
      Get.offNamed(Routes.CONGRATE);
    }
    return statusCode;
  }

  void logout() async {
    dioPack.Response response;
    String? token = Get.find<AuthService>().apiToken;

    response = await _httpClient!
        .getUri(Uri.parse(Constants.baseUrlFinal + Constants.logout),
            options: dioPack.Options(headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            }),
            cancelToken: dioPack.CancelToken());
    print(response.statusCode);
    if (response.statusCode == 200) {
      // Map<String, dynamic> map = json.decode(response.data);
      // User user = User();
      // user = User.fromJson(map);
      Get.offAllNamed(Routes.LOGIN);

      // Utils.updateConnectedUserLogin(user, check);
    }
  }
}
