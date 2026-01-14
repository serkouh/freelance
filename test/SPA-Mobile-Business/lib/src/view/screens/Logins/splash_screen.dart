import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spabuisiness/src/view/screens/Logins/login_view.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:http/http.dart' as http;

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    makeUpdateProfile();
  }

  makeUpdateProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? localId = prefs.getString('id').toString();
    Map<String, String> headers = {
      'Authorization': authToken,
      "Content-Type": "application/json"
    };

    try {
      String? aa = await FirebaseMessaging.instance.getToken();

      final response = await http.post(
        Uri.parse('https://app.spabooking.pro/api/auth/editProfil'),
        headers: headers,
        body: jsonEncode({
          "FCMToken": (aa ?? '0').toString(),
        }),
      );
      print(
          "-----------------------------------------------------------------------");
      print(response.body);
    } catch (e) {
      print(
          "-----------------------------------------------------------------------");
      print(e);
    }
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginView(comes: false)),
      );
    });
    /*SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    // If the token exists, make the API request
    if (authToken != null) {
      try {
        print(authToken);

        final response = await http.post(
          Uri.parse('$apiurl/api/getUserByToken'),
          headers: {'Authorization': authToken},
        );
        print(response.statusCode);
        print(response.body);
      } catch (error) {
        print(
            'Error: $error cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc');
      }
    } else {
      print('Error: Auth token not found');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginView(comes: false)),
      );
    }*/
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'lib/assets/splash-icon.png',
              width: 150,
            ),
            SizedBox(height: 30),
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(200.0),
                child: LinearProgressIndicator(
                  color: MainColor,
                  backgroundColor: Color(0xFFF5F5F5),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
