import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:mojanah/payments/pages/jail_profile.dart';
import 'package:mojanah/screens/home_screen.dart';
import 'package:mojanah/screens/login_screen.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // hide the status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Wait for 2 seconds

    // Retrieve the value from local storage
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer ${prefs.getString('token')}";

    /* String? authToken =
        "Bearer 849|VGSbRsFtaxXk7zP0oc1f0WTrANRDehKexpNN5maL4a7b59bf";*/

    try {
      print("$authToken good job code");

      final response = await http.post(
        Uri.parse('$apiurl/getUserByToken'),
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
        final responseData = json.decode(response.body);
        final List<dynamic>? mediaList = responseData['user']['media'];
        String imageUrl =
            "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

        if (mediaList != null && mediaList.isNotEmpty) {
          for (final media in mediaList) {
            if (media['collection_name'] == 'photo' ||
                media['collection_name'] == 'image') {
              imageUrl = media['original_url'];
              break;
            }
          }
        }
        print("wwwwwwwwwwwwwwwwwwwwwwwwww${responseData['user']['enabled']}");
        if (responseData['user']['enabled'] == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
          return;
        }
        print("imageUrl");
        print(imageUrl);
        String? token = responseData['token'];
        String? googleId = responseData['user']['google_id'];
        String? name = responseData['user']['username'];
        String? phone = responseData['user']['phone_number'];
        String? email = responseData['user']['email'];
        int? city = responseData['user']['city_id'];
        String? ID = responseData['user']['id'].toString();
        String? Validated = responseData['user']['valide'].toString();
        String solde = responseData['user']['account']['solde'] ?? '0';

        print('Token: $token');
        print('Google ID: $googleId');
        print('Name: $name');
        print('Phone: $phone');
        print('Email: $email');
        print('City ID: $city');
        print('ID: $ID');
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('googleId', googleId ?? '');
        prefs.setString('phone', phone ?? '');
        prefs.setString('name', name ?? '');
        prefs.setString('email', email ?? '');
        prefs.setString('token', token ?? '');
        prefs.setString('city', city?.toString() ?? '');
        prefs.setString('user_id', ID);
        prefs.setString('valide', Validated);
        prefs.setString('profile', imageUrl);
        prefs.setString('solde', solde);
        print(
            "phoooooooooooooooooooooooooooooooooooooooooooooooooooooooooone$phone");
        print(email.toString());
        print(name.toString());
        print(city.toString());
        if (phone == null || email == null || name == null || city == null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const jail_profile()),
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const HomeScreen(),
            ),
            (Route<dynamic> route) => false,
          );
        }
      } else {
        print("salam 4 ");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } catch (error) {
      print("salam 5 $error");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    // show the status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image(
                image: AssetImage('assets/images/logos/NewLogo.png'),
                width: 250,
                height: 250,
              ),
              SizedBox(
                height: 20,
              ),
              SpinKitRing(
                color: Color.fromRGBO(14, 114, 85, 1),
                size: 50.0,
                lineWidth: 3.0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
