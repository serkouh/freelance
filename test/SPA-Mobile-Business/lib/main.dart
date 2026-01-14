import 'package:flutter/material.dart';
import 'package:spabuisiness/src/app.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:localstorage/localstorage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel', 'High Importance Notifications',
    importance: Importance.high, playSound: true);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('A bg message just showed up :  ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: FirebaseOptions(
    apiKey: 'AIzaSyCQREAVNyocslbav3VlE6HJWrvBE-mb8es',
    appId: '1:255849447400:android:8957c0bc7c0f91cfb7ee5d',
    messagingSenderId: '255849447400',
    projectId: 'swap-rx',
    storageBucket: 'swap-rx.appspot.com',
  ));
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  await Future.wait([
    Prefs.init(), //! MUST REMAIN AT INDEX 0 - REST OF THE APP RELIES ON THAT
    SPAHttpClient().initialize(),
  ]);
  runApp(const MyApp());
}
