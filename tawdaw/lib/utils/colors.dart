import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeService {
  final lightTheme = ThemeData.light().copyWith(
    buttonTheme: ButtonThemeData(
      buttonColor: Colors.white,
    ),
    platform: TargetPlatform.iOS,
    useMaterial3: true,
    focusColor: const Color.fromARGB(255, 24, 128, 191),
    primaryColor: const Color.fromARGB(255, 24, 128, 191),
    highlightColor: const Color.fromARGB(255, 24, 128, 191),
    dividerColor: MyColors.darkGray,
    backgroundColor: Color.fromARGB(255, 242, 244, 253),
    hoverColor: const Color.fromARGB(255, 255, 254, 254),
    shadowColor: const Color.fromARGB(255, 184, 182, 182),
    textTheme: TextTheme(
      headline1: TextStyle(
          fontFamily: "Poppins",
          fontSize: 14.0,
          color: const Color.fromARGB(255, 121, 120, 120),
          fontWeight: FontWeight.w500),
      headline2: TextStyle(
          fontFamily: "Poppins",
          fontSize: 17.0,
          color: MyColors.darkBlue,
          fontWeight: FontWeight.w600),
      headline3: TextStyle(
          fontFamily: "Poppins",
          fontSize: 17.0,
          color: MyColors.darkBlue.withOpacity(0.5),
          fontWeight: FontWeight.w600),
      bodyText1: TextStyle(
          fontFamily: "Poppins",
          fontSize: 15.0,
          color: MyColors.darkBlue,
          fontWeight: FontWeight.w600),
      bodyText2: TextStyle(
          fontFamily: "Poppins",
          fontSize: 12.0,
          color: MyColors.darkBlue,
          fontWeight: FontWeight.w500),
    ),
    cardColor: const Color.fromARGB(255, 255, 255, 255),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
    ),

    iconTheme: IconThemeData(
      color: MyColors.darkBlue,
    ),
    // primaryColor: Colors.blueGrey.shade300,
  );
  final darkTheme = ThemeData.dark().copyWith(
      buttonTheme: ButtonThemeData(
        buttonColor: const Color.fromARGB(255, 237, 81, 7),
      ),
      useMaterial3: true,
      hoverColor: Colors.transparent,
      shadowColor: Colors.transparent,
      focusColor: const Color.fromARGB(255, 255, 255, 255),
      highlightColor: const Color.fromARGB(255, 237, 81, 7),
      cardColor: const Color.fromARGB(224, 37, 39, 53),
      backgroundColor: const Color.fromARGB(255, 26, 25, 25),
      primaryColor: const Color.fromARGB(255, 32, 32, 32),
      dividerColor: Colors.white,
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color.fromARGB(255, 35, 41, 65)),
      textTheme: TextTheme(
        headline1: TextStyle(
            fontFamily: "Poppins",
            fontSize: 15.0,
            color: const Color.fromARGB(255, 237, 81, 7),
            fontWeight: FontWeight.w500),
        headline2: TextStyle(
            fontFamily: "Poppins",
            fontSize: 17.0,
            color: const Color.fromARGB(255, 237, 81, 7),
            fontWeight: FontWeight.w600),
        headline3: TextStyle(
            fontFamily: "Poppins",
            fontSize: 17.0,
            color: Colors.white,
            fontWeight: FontWeight.w600),
        bodyText1: TextStyle(
            fontFamily: "Poppins",
            fontSize: 15.0,
            color: const Color.fromARGB(255, 237, 81, 7),
            fontWeight: FontWeight.w600),
        bodyText2: TextStyle(
            fontFamily: "Poppins",
            fontSize: 12.0,
            color: const Color.fromARGB(255, 237, 81, 7),
            fontWeight: FontWeight.w400),
      ),
      iconTheme: const IconThemeData(
        color: Color.fromARGB(255, 255, 255, 255),
      ));

  final _getStorage = GetStorage();
  final _darkThemeKey = "isDarkTheme";

  void saveThemeData(bool isDarkTheme) {
    _getStorage.write(_darkThemeKey, isDarkTheme);
  }

  bool isSavedDarkMode() {
    return _getStorage.read(_darkThemeKey) ?? false;
  }

  ThemeMode getThemeMode() {
    return isSavedDarkMode() ? ThemeMode.dark : ThemeMode.light;
  }

  void changeTheme() {
    Get.changeThemeMode(isSavedDarkMode() ? ThemeMode.light : ThemeMode.dark);
    saveThemeData(!isSavedDarkMode());
  }
}

class MyColors {
  // Light Blue color
  static MaterialColor lightBlue = const MaterialColor(0xFF2898EE, {
    50: Color(0xFFeaf5fd),
    100: Color(0xFFd4eafc),
    200: Color(0xFFbfe0fa),
    300: Color(0xFFa9d6f8),
    400: Color(0xFF94ccf7),
    500: Color(0xFF7ec1f5),
    600: Color(0xFF69b7f3),
    700: Color(0xFF53adf1),
    800: Color(0xFF3ea2f0),
    900: Color(0xFF2898ee),
  });

  // Dark Blue color
  static MaterialColor darkBlue = const MaterialColor(0xFF142157, {
    50: Color(0xFFe8e9ee),
    100: Color(0xFFd0d3dd),
    200: Color(0xFFb9bccd),
    300: Color(0xFFa1a6bc),
    400: Color(0xFF8a90ab),
    500: Color(0xFF727a9a),
    600: Color(0xFF5b6489),
    700: Color(0xFF434d79),
    800: Color(0xFF2c3768),
    900: Color(0xFF142157),
  });

  // CTA Magenta color
  static MaterialColor magenta = const MaterialColor(0xFFF14281, {
    50: Color(0xFFfeecf2),
    100: Color(0xFFfcd9e6),
    200: Color(0xFFfbc6d9),
    300: Color(0xFFf9b3cd),
    400: Color(0xFFf8a1c0),
    500: Color(0xFFf78eb3),
    600: Color(0xFFf57ba7),
    700: Color(0xFFf4689a),
    800: Color(0xFFf2558e),
    900: Color(0xFFF14281),
  });

  // Main Blue color
  static MaterialColor mainBlue = const MaterialColor(0xFF107ACC, {
    50: Color(0xFFe7f2fa),
    100: Color(0xFFcfe4f5),
    200: Color(0xFFb7d7f0),
    300: Color(0xFF9fcaeb),
    400: Color(0xFF88bde6),
    500: Color(0xFF70afe0),
    600: Color(0xFF58a2db),
    700: Color(0xFF4095d6),
    800: Color(0xFF2887d1),
    900: Color(0xFF107ACC),
  });

  static Color bgGray = const Color(0xFFF6FCFF);
  static Color lightGray = const Color(0xFFEAEBEE);
  static Color darkGray = const Color(0xFFB3B1B4);
  static Color jade = const Color(0xFF001A24);
  static Color whitePink = Colors.pink;
  static Color blue = Colors.blue;
  static Color navy = const Color.fromARGB(255, 20, 33, 87);
  static Color darkPink = const Color.fromARGB(255, 63, 0, 113);
}
