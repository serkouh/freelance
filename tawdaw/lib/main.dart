import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tawdaw/generated/l10n.dart';
import 'package:tawdaw/routes/theme1_app_pages.dart';
import 'package:tawdaw/screens/auth/view/LangueScreen.dart';
import 'package:tawdaw/screens/auth/view/login/login_card.dart';
import 'package:tawdaw/services/TranslationService.dart';
import 'package:tawdaw/services/auth_service.dart';

import 'lang/translation.dart';
import 'utils/colors.dart';

GlobalKey<NavigatorState> navigatorkey = GlobalKey<NavigatorState>();
void initServices() async {
  Get.log('starting services ...');
  await GetStorage.init();
  await Get.putAsync(() => AuthService().init());
  await Get.putAsync(() => TranslationService().init());

  Get.log('All services started..');
}

void main() async {
  ThemeService().getThemeMode();
  WidgetsFlutterBinding.ensureInitialized();

  initServices();
  runApp(GetMaterialApp(
    //  showPerformanceOverlay: true,
    localizationsDelegates: [
      GlobalCupertinoLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    // supportedLocales: [
    //   const Locale("ar", "AE"),
    //   const Locale("fr", "FR"), // OR Locale('ar', 'AE') OR Other RTL locales
    // ],
    // localizationsDelegates:  Get.delegate(),
    supportedLocales: S.delegate.supportedLocales,
    initialRoute: Theme1AppPages.INITIAL,
    getPages: Theme1AppPages.routes,

    navigatorKey: navigatorkey,
    translations: TranslationService().translations.value,
    debugShowCheckedModeBanner: false,
    locale: TranslationService().currentLocales, // Not Get.deviceLocale
    fallbackLocale: TranslationService().currentLocales,

    title: 'Tawdaw',
    // primarySwatch: ThemeService().lightTheme.primaryColor,
    //   appBarTheme: Theme.of(context)
    //       .appBarTheme
    //       .copyWith(systemOverlayStyle: SystemUiOverlayStyle.dark),

    theme: ThemeService().lightTheme,
    darkTheme: ThemeService().darkTheme,
    themeMode: ThemeMode.light,
    // home: const LangueScreen(),
  ));
}
