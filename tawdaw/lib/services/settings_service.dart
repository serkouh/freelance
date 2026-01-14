/*
 * File name: settings_service.dart
 * Last modified: 2023.02.09 at 15:56:09
 * Author: SmarterVision - https://codecanyon.net/user/smartervision
 * Copyright (c) 2023
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsService extends GetxService {
  // final setting = Setting().obs;
  // GetStorage _box;

  // SettingRepository _settingsRepo;

  // SettingsService() {
  //   _settingsRepo = new SettingRepository();
  //   _box = new GetStorage();
  // }

  // Future<SettingsService> init() async {
  //   address.listen((Address _address) {
  //     _box.write('current_address', _address.toJson());
  //   });
  //   setting.value = await _settingsRepo.get();
  //   setting.value.modules = await _settingsRepo.getModules();
  //   return this;
  // }

  // String _getLocale() {
  //   String _locale = GetStorage().read<String>('language');
  //   if (_locale == null || _locale.isEmpty) {
  //     _locale = setting.value.mobileLanguage;
  //   }
  //   return _locale;
  // }
}
