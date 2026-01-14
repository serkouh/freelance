import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/models/subscription_pack.dart';

class Prefs {
  static SharedPreferences? _prefsInstance;

  static Future<SharedPreferences> get _instance async {
    _prefsInstance ??= await SharedPreferences.getInstance();
    return _prefsInstance!;
  }

  static Future<bool> clearAllData() async {
    bool? isCleared = await _prefsInstance!.clear();
    return isCleared;
  }

  /// call this method from iniState() function of mainApp().
  static Future<SharedPreferences> init() async {
    _prefsInstance = await _instance;
    return _prefsInstance!;
  }

  static Future<bool> setUserId(String config) async {
    final prefs = await _instance;
    return prefs.setString('id', config);
  }

  static String getUserId() {
    return _prefsInstance!.getString('id') ?? '';
  }

  static Future<bool> setUserRole(String config) async {
    final prefs = await _instance;
    return prefs.setString('userRole', config);
  }

  static String getUserRole() {
    return _prefsInstance!.getString('userRole') ?? '';
  }

  static Future<bool> setAuthToken(String config) async {
    final prefs = await _instance;
    return prefs.setString('authToken', config);
  }

  static String getAuthToken() {
    return _prefsInstance!.getString('authToken') ?? '';
  }

  static Future<bool> setUserName(String config) async {
    final prefs = await _instance;
    return prefs.setString('name', config);
  }

  static String getUserImage() {
    return _prefsInstance!.getString('image') ?? '';
  }

  static Future<bool> setUserImage(String config) async {
    final prefs = await _instance;
    return prefs.setString('image', config);
  }

  static String getUserName() {
    return _prefsInstance!.getString('name') ?? '';
  }

  static String loadLanguage() {
    return _prefsInstance!.getString('selectedLanguage') ?? 'Frensh';
  }

  static Future<bool> saveLanguage(String language) async {
    final prefs = await _instance;
    return prefs.setString('selectedLanguage', language);
  }

  static Future<bool> storeSubscriptionPack(SubscriptionPack pack) async {
    final prefs = await _instance;
    return prefs.setString('subscription_pack', jsonEncode(pack.toJson()));
  }

  static SubscriptionPack? loadSubscriptionPack() {
    final pack = _prefsInstance!.getString('subscription_pack');
    if (pack != null) return SubscriptionPack.fromJson(jsonDecode(pack));
    return null;
  }
}
