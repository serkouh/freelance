// ignore_for_file: file_names
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawdaw/generated/l10n.dart';

import '../lang/translation.dart';

class TranslationService extends GetxService {
  final translations = TranslationLocale().obs;

  static List<String> languages = [];
  GetStorage? _box;

  TranslationService() {
    _box = new GetStorage();
  }

  Future<TranslationService> init() async {
    await getLocale();
    return this;
  }

  Future<void> getLocale() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? locale = prefs.getString('language');

    if (prefs.containsKey("language")) {
      currentLocale.value = Locale("${fromStringToLocale("$locale")}");
      Get.updateLocale(currentLocale.value);
    } else {
      currentLocale;
    }
  }

  Future<String?> getCurrentLanguage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    print("lnguage is please " + prefs.getString('language').toString());
    return prefs.getString('language');
  }

  String fromStringToLocale(String locale) {
    if (locale.contains('_')) {
      return locale.split('_').elementAt(0);
    } else {
      return locale;
    }
  }

  late var currentLocale =
      Locale("${fromStringToLocale(Platform.localeName)}").obs;

  Locale get currentLocales => currentLocale.value;

  void changeLanguageCode(String languageCode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    currentLocale.value = Locale("${fromStringToLocale(languageCode)}");
    prefs.setString('language', languageCode);
    Get.updateLocale(currentLocale.value);
  }
}
