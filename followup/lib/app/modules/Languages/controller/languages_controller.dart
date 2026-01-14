import 'dart:developer';

import 'package:followup/generated/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../../utils/assets.dart';
import '../../../services/TranslationService.dart';

class LanguageController extends GetxController {
  TextEditingController controllerPassword = TextEditingController(), controllerEmail = TextEditingController();
  var translationService = Get.find<TranslationService>().currentLocale.value;
  var selectedLanguage;
  // translationService.languageCode== "fr_FR" ?0 : 1

  List languages = [
    {"name": S.current.french, "image": frenchLogo, "local": 'fr_FR'},
    {"name": S.current.arabic, "image": arabLogo, "local": 'ar_AR'},
    {"name": S.current.english, "image": unitedkingdomLogo, "local": 'en_US'},
  ];

  bool loading = false;

  @override
  void onClose() {
    controllerEmail.dispose();
    controllerPassword.dispose();
    super.dispose();
  }
}
