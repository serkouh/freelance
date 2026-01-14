/*
 * File name: auth_service.dart
 * Last modified: 2022.10.16 at 12:23:16
 * Author: SmarterVision - https://codecanyon.net/user/smartervision
 * Copyright (c) 2022
 */

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Provider/auth_provider.dart';
import '../Routes/app_routes.dart';
import '../models/user_login_model.dart';
import '../screens/auth/controller/auth_controller.dart';

class AuthService extends GetxService {
  final user = User().obs;
  late GetStorage _box;

  AuthService() {
    _box = new GetStorage();
  }

  Future<AuthService> init() async {
    // Get.log(_box.hasData('current_user').toString());
    await isFirstEnter();
    user.listen((User _user) {
      //  if (Get.isRegistered<SettingsService>()) {
      // //   // Get.find<SettingsService>().address.value.userId = _user.id;
      // }
      _box.write('current_user', _user.toJson());
    });

    return this;
  }

  void getCurrentUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    String? email = prefs.getString('email');
    String? password = prefs.getString('password');
    if (email != null && password != null) {
      AuthApiProvider().userLogin(email, password);
    }
    // if (_box.hasData('current_user')) {
    //   Get.offAndToNamed(Routes.HOME);
    // }
    else {
      Get.toNamed(Routes.LOGIN);
    }
  }

  late bool userIsLoggedIn;

  Future isFirstEnter() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey('isFirstEnter')) {
      // user.value = User.fromJson(await _box.read('current_user'));
      // user.value.profile?.isActive = true;

      // Get.offAndToNamed(Routes.HOME);
      Future.delayed(
        Duration(milliseconds: 2000),
        () => getCurrentUser(),
      );

      // Get.log("user admin ${user.value}");
    }
    // if (status == true) {
    //   Future.delayed(
    //       Duration(milliseconds: 2000), () => Get.offAndToNamed(Routes.HOME));
    // }

    else {
      Future.delayed(
          Duration(milliseconds: 2000), () => Get.toNamed(Routes.LANGUAGE));

      // user.value.profile?.isActive = false;
    }
  }

  Future removeCurrentUser() async {
    // user.value = User();
    Get.log("${user.value.token}");
    // LoginRepository().logout();
    await _box.remove('current_user');
  }

  Future isRoleChanged() async {
    // try {
    //   var _user = await _loginRepo.getCurrentUser();
    //   if (_user.isSalonOwner != user.value.isSalonOwner) {
    //     return true;
    //   }
    //   return false;
    // } catch (e) {
    //   print(e);
    // }
  }

  bool get isAuth => (user.value.userData!.buyer!.isActive == "confirmed");
  String? get apiToken => user.value.token;
  // String get apiToken => (user.value.isActive ?? false) ? user.value. : '';
}
