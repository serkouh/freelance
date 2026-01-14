import 'package:flutter/material.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class SelectedLangProvider extends ChangeNotifier {
  String _selectedLang = 'French';

  SelectedLangProvider() {
    selectedLanguage = Prefs.loadLanguage();
  }

  String get selectedLanguageCode {
    final Map<String, String> countryCodes = {
      'English': "en",
      'French': "fr",
      'Arabic': "ar",
    };
    if (!countryCodes.keys.contains(selectedLanguage)) {
      return 'fr';
    }
    return countryCodes[selectedLanguage]!;
  }

  String? get selectedLocale => {
        'English': null,
        'French': "fr_FR",
        'Arabic': "ar",
      }[selectedLanguage];

  changeLang(String lang) async {
    await Prefs.saveLanguage(lang);
    selectedLanguage = lang;
  }

  String get selectedLanguage => _selectedLang;
  void set selectedLanguage(String val) {
    if (val != _selectedLang) {
      Prefs.saveLanguage(val);
      _selectedLang = val;
      notifyListeners();
    }
  }

  String translate(String key) {
    if (selectedLanguage == "English") {
      return AllEnglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return AllArabic[key] ?? key;
    } else {
      return key;
    }
  }
}
