import 'dart:async';

import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:aircub/screens/home_page.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DoubleClickExit extends StatelessWidget {
  final Widget screen;
  final bool exitApp;
  final String message;
  final bool isClient;
  DoubleClickExit({
    Key? key,
    required this.screen,
    required this.message,
    this.exitApp = false,
    this.isClient = true,
  }) : super(key: key);

  bool _isBackPressed = false;
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (exitApp) {
          if (_isBackPressed) {
            SystemNavigator.pop();
            return Future.value(false);
          } else {
            _isBackPressed = true;
            ElegantNotification.info(
              animationDuration: const Duration(milliseconds: 600),
              width: 360,
              notificationPosition: NotificationPosition.bottomCenter,
              animation: AnimationType.fromBottom,
              showProgressIndicator: false,
              description: Text(message),
              onDismiss: () {},
            ).show(context);
            Timer(const Duration(seconds: 2), () {
              _isBackPressed = false;
            });
            return Future.value(false);
          }
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    isClient ? MyHomePage() : PrestataireHomepage()),
            (route) => false,
          );
          return Future.value(false);
        }
      },
      child: screen,
    );
  }
}
