// ignore_for_file: file_names
// ignore: use_key_in_widget_constructors

import 'dart:convert';

import 'package:followup/utils/assets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:followup/Values/AppTheme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/auth_controller.dart';

class SplashPage extends GetView<AuthController> {
  static const routeName = '/';

  const SplashPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              logo_icon,
              width: 158,
            ),
            const SizedBox(height: 10),
            const CircularProgressIndicator(
              color: Color.fromARGB(255, 226, 66, 3),
              strokeWidth: 2.0,
            )
          ],
        ),
      ),
    );
  }
}


/**
 *  return FutureBuilder(
      future: controller
          .checkConnectedUser(), // a previously-obtained Future<String> or null
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.active:

          case ConnectionState.waiting:
            // FirebaseDynamicLinks.instance.onLink.listen((dynamicLink) async {
            //   final Uri deepLink = dynamicLink.link;
            //   controller.handleLinkData(dynamicLink);
            // }, onError: (e) async {});
            print("waiting");

            return Scaffold(
              backgroundColor: AppTheme.blue,
              body: Center(
                child: Image.asset(
                  "Assets/app_logo.png",
                  height: 102,
                  width: 208,
                ),
              ),
            );
          case ConnectionState.none:
            // ignore: avoid_print
            print("none");

            break;
          case ConnectionState.done:
            if (snapshot.hasData) {
              // ignore: avoid_print
              print("done has data ${snapshot.data}");
              if (snapshot.data == -1) {
                Future.delayed(
                  Duration(milliseconds: 200),
                  () => Get.toNamed(Walkthrough.routeName),
                );
                // SchedulerBinding.instance.addPostFrameCallback((_) {
                // });
              }
              if (snapshot.data == 1) {
                Get.toNamed(Routes.home_activity);

                // SchedulerBinding.instance.addPostFrameCallback((_) {
                //   Navigator.pushReplacementNamed(
                //       context, HomeActivity.routeName);
                // });
              }
              if (snapshot.data == 0) {
                print(0);
                // SchedulerBinding.instance.addPostFrameCallback((_) {
                //AnalyticsActivities.setEvent(AnalyticsActivities.open_app_from_link, null);
                Get.offAndToNamed(SignIn.routeName);
                Get.toNamed(VerifMail.routeName,
                    arguments:
                        ScreenArguments(linkToken: controller.initialLink));
                // });
              }
            }
        }
        return Scaffold(
          backgroundColor: AppTheme.blue,
          body: Center(
            child: Image.asset(
              "Assets/app_logo.png",
              height: 102,
              width: 208,
            ),
          ),
        );
      },
    );

 */