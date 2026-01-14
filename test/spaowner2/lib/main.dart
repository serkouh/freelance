import 'package:flutter/material.dart';
import 'package:spaowner2/src/app.dart';
import 'package:spaowner2/src/services/db/prefs.dart';
import 'package:spaowner2/src/services/http-client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Prefs.init(), //! MUST REMAIN AT INDEX 0 - REST OF THE APP RELIES ON THAT
    SPAHttpClient().initialize(),
  ]);
  runApp(const MyApp());
}
