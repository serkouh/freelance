import 'dart:async';
import 'dart:convert';
import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:aircub/screens/home_page.dart';
import 'package:aircub/screens/login_view.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<int?> readValueFromSharedPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('storedValue');
  }

  Future<void> _navigateToNextScreen() async {
    // Wait for 2 seconds

    // Retrieve the value from local storage
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? time = prefs.getString('time').toString();

    try {
      print(authToken.toString() + " good job code");

      final response = await http.post(
        Uri.parse('https://app.aircub.ma/api/refresh-token'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken
        },
      );
      print(response.statusCode);
      jsonDecode(response.body).forEach((key, value) {
        print('$key: $value');
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);
        String tokenFromResponse = data['access_token'];
        List<dynamic> userData = data['roles'];
        List<String> user = userData.cast<String>().toList();
        prefs.setString('authToken', tokenFromResponse);
        prefs.setString('time', DateTime.now().toString().substring(0, 10));
        print("salam 1 ");
        print(user);
        if (user.contains('Prestataire')) {
          int? storedValue = await readValueFromSharedPreferences();
          if (storedValue != null && storedValue != 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => PrestataireHomepage()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MyHomePage()),
            );
          }
        } else {
          print("salam 3");
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MyHomePage()),
          );
        }
      } else {
        print("salam 4 ");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => LoginView(
                    comes: false,
                  )),
        );
      }
    } catch (error) {
      print("salam 5 " + error.toString());

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => LoginView(
                  comes: false,
                )),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          'assets/logo 2-01.png',
          // Replace with the correct path to your image asset
          width: 300,
          height: 200,
        ),
      ),
    );
  }
}

class YourNextScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Replace this with the actual widget for your next screen
    return Scaffold(
      appBar: AppBar(
        title: const Text('Next Screen'),
      ),
      body: const Center(
        child: Text('Welcome to the next screen!'),
      ),
    );
  }
}
