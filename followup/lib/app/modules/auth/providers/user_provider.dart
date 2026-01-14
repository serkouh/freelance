import 'dart:convert';

import 'package:followup/app/data/models/registerInfo.dart';
import 'package:dio/dio.dart' as dioPack;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:followup/app/Constants/constants.dart';
import 'package:followup/app/modules/auth/providers/dio_client.dart';
import 'package:followup/app/data/models/user_model.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/app/services/auth_service.dart';
import 'package:followup/utils/utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends GetConnect {
  final dio = dioPack.Dio();
  DioClient? _httpClient;
  var userinLocal = Get.find<AuthService>().user;
  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
  late GetStorage _box;

  UserProvider() {
    _box = GetStorage();
    baseUrl = Constants.baseUrlFinal;
    _httpClient = DioClient(baseUrl.toString(), dioPack.Dio());
  }

  Future<UserProvider> init() async {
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
      options: dioPack.Options(
        followRedirects: false,
        validateStatus: (status) {
          return status! < 500;
        },
      ),
      data: {
        "Matricule": email,
        "password": password,
      },
    );
    if (response.statusCode == 200) {
      var map = response.data;

      User user = User.fromJson(map);
      await _box.write('current_user', user.toJson());

      userinLocal.value = user;
      // Get.toNamed(Routes.HOME_ACTIVITY);
      Get.offAllNamed(Routes.HOME_ACTIVITY, predicate: (route) => Get.currentRoute == Routes.HOME_ACTIVITY);

      return user;
      // } else {

      //    Get.showSnackbar(
      //        Utils.ErrorSnackBar(message: map["message"].toString()));
      // }

      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);

      // Utils.updateConnectedUserLogin(user, check);
    } else {
      var map = response.data;
      final snackBar = SnackBar(
        backgroundColor: Color.fromARGB(255, 207, 28, 5),
        content: Text(
          map["message"].toString(),
          style: TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          label: '',
          onPressed: () {
            Get.focusScope?.unfocus();

            // Some code to undo the change.
          },
        ),
      );

      // Find the ScaffoldMessenger in the widget tree
      // and use it to show a SnackBar.
      ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
    }
    throw Exception('Something wrong try again'.tr);
  }

  Future<dioPack.Response> register(RegisterInfo info) async {
    dioPack.Response response;
    response = await _httpClient!.postUri(
      Uri.parse(Constants.baseUrlFinal + Constants.Register),
      options: dioPack.Options(
        followRedirects: false,
        validateStatus: (int? status) {
          return status! < 500;
        },
      ),
      data: jsonEncode(info),
    );

    return response;
  }

  Future<bool> logout() async {
    bool isSuccess = false;
    try {
      dioPack.Response response;
      String? token = Get.find<AuthService>().apiToken;

      response = await _httpClient!.postUri(
        Uri.parse(Constants.baseUrlFinal + Constants.logout),
        options: dioPack.Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        ),
        cancelToken: dioPack.CancelToken(),
      );
      if (response.statusCode == 200) {
        // Map<String, dynamic> map = json.decode(response.data);
        // User user = User();
        // user = User.fromJson(map);
        // Get.log('--------------ddd-----------------------------');
        // print(response.data);
        // Get.log('-------------------------------------------');
        _box.remove('current_user');
        userinLocal.value = User();

        isSuccess = true;

        // Utils.updateConnectedUserLogin(user, check);
      } else {
        throw "Error logging out";
      }
    } catch (e) {
      Get.printError(info: "Error while trying to logout: ${e.toString()}");
    }
    return isSuccess;
  }

  Future<Map<String, dynamic>> uploadImageToServer(String base64Image) async {
    Map<String, dynamic> retVal = {"isSuccess": false, "imageUrl": "", "message": ""};

    try {
      dioPack.Response response;
      String? token = Get.find<AuthService>().apiToken;
      String? matricule = Get.find<AuthService>().user.value.user!.matricule;

      final data = {
        "image": base64Image,
        "matricule": matricule,
      };

      response = await _httpClient!.postUri(
        Uri.parse(Constants.baseUrlFinal + Constants.update_photo),
        options: dioPack.Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        ),
        data: data,
        cancelToken: dioPack.CancelToken(),
      );
      if (response.statusCode == 200) {
        retVal['isSuccess'] = true;
        retVal['imageUrl'] = response.data['imageUrl'];
        retVal['message'] = response.data['message'];
      } else {
        retVal['message'] = response.data['message'];
        throw "Error updating image";
      }
    } catch (e) {
      Get.printError(info: "Error while trying to logout: ${e.toString()}");
    }
    return retVal;
  }
}
