//import 'package:followup/app/modules/auth/controllers/auth_controller.dart';
import 'package:followup/app/modules/auth/controllers/auth_controller.dart';
import 'package:followup/app/services/TranslationService.dart';
import 'package:followup/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:followup/Values/AppTheme.dart';
import 'package:followup/app/services/auth_service.dart';

import 'app/routes/app_pages.dart';

void initServices() async {
  Get.log('starting services ...');
  await Future.wait([
    GetStorage.init(),
    Get.putAsync(() => AuthService().init()),
    Get.putAsync(() => TranslationService().init()),
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  ]);

  Get.log('All services started..');
}

void main() async {
  // FlutterError.onError = (FlutterErrorDetails details) {
  //   FlutterError.dumpErrorToConsole(details);
  // };

  WidgetsFlutterBinding.ensureInitialized();
  initServices();
  Get.put(() => AuthController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: "MyFollowap",
      debugShowCheckedModeBanner: false,
      initialRoute: AppPages.INITIAL,
      translations: TranslationService().translations.value,
      locale: TranslationService().currentLocales,
      fallbackLocale: TranslationService().currentLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      theme: ThemeData(
        fontFamily: "Poppins",
        useMaterial3: true,
        primarySwatch: AppTheme.customColor,

        // appBarTheme: Tcheme.of(Get.context!)
        //     .appBarTheme
        //     .copyWith(systemOverlayStyle: SystemUiOverlayStyle.dark),
        // platform: TargetPlatform.iOS,
      ),
      getPages: AppPages.routes,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: child ?? Container(),
        );
      },
      // navigatorKey: Utils.navigatorkey,
    );
  }
}
