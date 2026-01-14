/*
 * File name: auth_service.dart
 * Last modified: 2022.10.16 at 12:23:16
 * Author: SmarterVision - https://codecanyon.net/user/smartervision
 * Copyright (c) 2022
 */

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:followup/app/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../routes/app_pages.dart';

class AuthService extends GetxService {
  final user = User().obs;
  late GetStorage _box;

  AuthService() {
    _box = GetStorage();

    final userSavedData = _box.read("current_user");
    if (userSavedData != null) {
      user.value = User.fromJson(userSavedData);
    }
  }

  Future<AuthService> init() async {
    // Get.log(_box.hasData('current_user').toString());
    await isFirstEnter();

    user.listen((User user) {
      //  if (Get.isRegistered<SettingsService>()) {
      // //   // Get.find<SettingsService>().address.value.userId = _user.id;
      // }
      _box.write('current_user', user.toJson());
    });

    return this;
  }

  Future isFirstEnter() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    const delayDur = Duration(milliseconds: 2000);
    if (prefs.getBool('isFirstEnter') == false) {
      Future.delayed(
        delayDur,
        () => Get.offAndToNamed(Routes.AUTH),
      );
    } else {
      Future.delayed(
        delayDur,
        () => Get.toNamed(Routes.LANGUAGE),
      );
      // Future.delayed(
      //     Duration(milliseconds: 2000), () => Get.offAndToNamed(Routes.AUTH));

      // user.value.profile?.isActive = false;
    }
  }

  // void getCurrentUser() async {
  //   final SharedPreferences prefs = await SharedPreferences.getInstance();

  //   String? email = prefs.getString('email');
  //   String? password = prefs.getString('password');
  //   if (email != null && password != null) {
  //     // AuthApiProvider().userLogin(email, password);
  //   }
  //   // if (_box.hasData('current_user')) {
  //   //   Get.offAndToNamed(Routes.HOME);
  //   // }
  //   else {
  //     Get.toNamed(Routes.LOGIN);
  //   }
  // }

  late bool userIsLoggedIn;

  // Future isFirstEnter() async {

  //     Future.delayed(
  //       Duration(milliseconds: 2000),
  //       () => getCurrentUser(),
  //     );

  //   }

  // Future removeCurrentUser() async {
  //   // user.value = User();
  //   Get.log("${user.value.token}");
  //   // LoginRepository().logout();
  //   await _box.remove('current_user');
  // }

  // bool get isAuth => (user.value.userData!.buyer!.isActive == "confirmed");
  String? get apiToken => user.value.token;
  // String get apiToken => (user.value.isActive ?? false) ? user.value. : '';
}
