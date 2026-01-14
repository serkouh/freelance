import 'package:aircub/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:translator/translator.dart';

abstract class FuncsHelper {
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

      DevLogger.log(langCode, cause: 'google translation api');
      DevLogger.log(translation, cause: 'google translation api');
      return translation.toString();
    } catch (e) {
      DevLogger.log(e, cause: 'google translation api');
      return text;
    }
  }
}
