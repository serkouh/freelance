import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translator/translator.dart';

class FuncHelpers {
  /// [percentage] ex: 30 for 30%, 40 for 40%...
  static double getDeviceWidth(BuildContext context, [int? percentage]) => MediaQuery.of(context).size.width * (percentage != null ? (percentage / 100) : 1);
  static double getDeviceHeight(BuildContext context) => MediaQuery.of(context).size.height;

  static String capitalizeString(String str) {
    List<String> words = str.split(' ');
    List<String> capitalizedWords = words.map((word) {
      if (word.isNotEmpty) {
        return word.substring(0, 1).toUpperCase() + word.substring(1).toLowerCase();
      } else {
        return '';
      }
    }).toList();
    return capitalizedWords.join(' ');
  }

  static Future<String> googleTranslate(String text, {bool ignoreFr = true}) async {
    try {
      final translator = GoogleTranslator();
      final _prefs = await SharedPreferences.getInstance();
      final selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      final langCode = selectedLanguage.toLowerCase().substring(0, 2);
      if (ignoreFr && langCode == 'fr') {
        return text;
      }
      var translation = await translator.translate(text.toString().trim(), to: langCode);

      return translation.toString();
    } catch (e) {
      return text;
    }
  }
}
