import 'package:radiologieapp/config/routes/app_router.dart';
import 'package:radiologieapp/config/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/screens/splash_screen.dart';

void main() {
  initializeDateFormatting('fr_FR', null)
      .then((_) => runApp(const ProviderScope(child: MainApp())));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    /* return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'SWAP Rx',
      theme: theme,
      // routerConfig: GoRouterSetup.router,
    );*/
    return MaterialApp(
      title: 'Spa Business',
      debugShowCheckedModeBanner: false,
      color: Colors.white,
      themeMode: ThemeMode.light,
      theme: ThemeData(
          canvasColor: Colors.white,
          cardColor: Colors.white,
          cardTheme: CardTheme(color: Colors.white),
          colorScheme: ColorScheme.fromSeed(
            background: Color.fromARGB(255, 254, 254, 254),
            seedColor: Color(0xFF1B3FAB),
          )),

      supportedLocales: [Locale('en'), Locale('ar'), Locale('fr')],
      home: SplashScreen(),
      // home: VerifyEmailScreen(),
    );
  }
}
