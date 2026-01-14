import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/models/subscription_pack.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Logins/splash_screen.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/view/screens/Logins/subscription_packs.dart';

class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (BuildContext context, prefsSnap) {
        final bool _hasData =
            prefsSnap.hasData ? prefsSnap.data != null : false;
        if (_hasData) {
          final _prefsSnapData = prefsSnap.data!;
          final authToken = _prefsSnapData.getString("authToken");
          final id = _prefsSnapData.getString("id");
          final subscription = _prefsSnapData.getString("subscription");
          DevLogger.log("AUTH TOKEN: $authToken");
          DevLogger.log("USER ID: $id");
          DevLogger.log("SELECTED SUBSCRIPTION: $subscription");
          // if (true) {
          if ((authToken?.isNotEmpty ?? false) &&
              (subscription == null ||
                  subscription.isEmpty ||
                  subscription == 'not have subscription')) {
            return SubscriptionPacksScreen();
          }
          if (authToken != null && authToken.isNotEmpty) {
            return dashboard();
          } else {
            return SplashScreen();
          }
        } else {
          return Container();
        }
      },
    );
  }
}
