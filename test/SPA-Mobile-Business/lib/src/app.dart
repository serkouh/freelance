import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spabuisiness/src/models/subscription_pack.dart';
import 'package:spabuisiness/src/state/providers/settings/selected_lang_provider.dart';
import 'package:spabuisiness/src/state/providers/subscription/subscription_provider.dart';
import 'package:spabuisiness/src/utils/theme.dart';
import 'package:spabuisiness/src/view/root.dart';
import 'package:spabuisiness/src/view/screens/Logins/splash_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:syncfusion_localizations/syncfusion_localizations.dart';

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SelectedLangProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
      ],
      builder: (context, _) {
        return MaterialApp(
          title: 'Spa Business',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.defaultTheme(),
          color: Colors.white,
          themeMode: ThemeMode.light,
          locale: Locale(
              Provider.of<SelectedLangProvider>(context).selectedLanguageCode),
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            SfGlobalLocalizations.delegate,
          ],
          supportedLocales: [
            Locale('en', ''),
            Locale('ar', ''),
            Locale('fr', ''),
          ],
          home: Root(),
          // home: VerifyEmailScreen(),
        );
      },
    );
  }
}
