import 'dart:async';
import 'package:flutter/material.dart';

import 'package:spabuisiness/Screens/Logins/login_view.dart';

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

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(Duration(seconds: 1)); // Add this line

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginView(comes: false)),
    );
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
        child: Image.asset(
          'lib/assets/WhatsApp Image 2024-02-28 at 15.18.36-Photoroom.png-Photoroom.png',
          // Replace with the correct path to your image asset
          width: 200,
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
