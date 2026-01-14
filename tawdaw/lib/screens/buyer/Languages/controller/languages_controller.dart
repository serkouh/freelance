import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../../services/TranslationService.dart';
import '../../../../utils/assets.dart';

class LanguageController extends GetxController {
  var translationService = Get.find<TranslationService>().currentLocale.value;
  var selectedLanguage;

  // List of available languages
  List languages = [
    {"name": "French", "image": frenchLogo, "local": 'fr_FR'},
    {"name": "Arabic", "image": arabLogo, "local": 'ar_AR'},
  ];

  @override
  Future<void> onInit() async {
    print("here is the current language " + "Phone".tr);
    selectedLanguage = "Phone".tr == "الهاتف" ? 1 : 0;

    super.onInit();
  }

  @override
  void onClose() {
    super.dispose();
  }
}
