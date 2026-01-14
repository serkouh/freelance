import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:aircub/screens/home_page.dart';
import 'package:aircub/screens/login_view.dart';
import 'package:aircub/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  /* await initializeDateFormatting('ar');
  await initializeDateFormatting('fr');
  await initializeDateFormatting('en');*/

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Air cub',
      theme: ThemeData(primarySwatch: createMaterialColor(const Color(0xFF005187)), useMaterial3: false),
      home: SplashScreen(),
      // home: PrestataireHomepage(),
      localizationsDelegates: const [GlobalMaterialLocalizations.delegate],
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
    );
  }

  MaterialColor createMaterialColor(Color color) {
    List<int> strengths = <int>[50, 100, 200, 300, 400, 500, 600, 700, 800, 900];
    Map<int, Color> swatch = <int, Color>{};
    final int r = color.red, g = color.green, b = color.blue;

    for (int strength in strengths) {
      final double weight = 1.0 - (strength / 900);
      swatch[strength] = Color.fromRGBO(
        r,
        g,
        b,
        weight,
      );
    }

    return MaterialColor(color.value, swatch);
  }
}
