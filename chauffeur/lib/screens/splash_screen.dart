import 'dart:convert';

import 'package:chauffeur/screens/cars/AllVoiture.dart';
import 'package:chauffeur/screens/cars/createCar.dart';
import 'package:chauffeur/screens/entry.dart/jail_profile.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/screens/login_screen.dart';
import 'package:chauffeur/screens/profile_screen.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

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
    String? authToken = "Bearer ${prefs.getString('token2')}";
    /* String? authToken =
        "Bearer 1886|I9KV50dyFzum8hgRFTCtBWhyXMziGRREUILFJ1BS0a422261";*/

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
      if ((response.statusCode == 200 || response.statusCode == 201)) {
        final responseData = json.decode(response.body);
        final List<dynamic>? mediaList = responseData['user']['media'];
        String imageUrl =
            "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

        if (mediaList != null && mediaList.isNotEmpty) {
          for (final media in mediaList) {
            if (media['collection_name'] == 'photo') {
              imageUrl = media['original_url'];
              break;
            }
          }
        }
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
        String? googleId2 = responseData['user']['google_id'];
        String? name = responseData['user']['username'];
        String? phone = responseData['user']['phone_number'];
        String? email = responseData['user']['email'];
        int? city = responseData['user']['city_id'];
        String? ID = responseData['user']['id'].toString();
        String? Validated = responseData['user']['valide'].toString();
        String? apitoken = responseData['user']['api_token'].toString();
        String solde = responseData['user']['account']['solde'] ?? '0';

        String enabaled = "";

        print('Token: $token');
        print('Google ID: $googleId2');
        print('Name: $name');
        print('Phone: $phone');
        print('Email: $email');
        print('City ID: $city');
        print('ID: $ID');
        print("rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr");
        print(enabaled);
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        if (responseData['user'] != null &&
            responseData['user']['vehicule_enabled'] != null &&
            responseData['user']['vehicule_enabled']['category_id'] != null) {
          String categoryId = responseData['user']['vehicule_enabled']
                  ['category_id']
              .toString();
          if (responseData['user']['vehicule_enabled']['valid'].toString() ==
              "1") {
            enabaled =
                responseData['user']['vehicule_enabled']['id'].toString();
          }
          await prefs.setString('default_car_cat', categoryId);
          print('Category ID saved successfully: $categoryId');
        } else {
          await prefs.setString('default_car_cat', "-1");
        }
        prefs.setString('profile2', imageUrl);

        prefs.setString('googleId2', googleId2 ?? '');
        prefs.setString('phone2', phone ?? '');
        prefs.setString('name2', name ?? '');
        prefs.setString('email2', email ?? '');
        prefs.setString('token2', token ?? '');
        prefs.setString('city2', city?.toString() ?? '');
        prefs.setString('user_id2', ID);
        prefs.setString('valide2', Validated);
        prefs.setString('default_car', enabaled);
        prefs.setString('apitoken2', apitoken);
        prefs.setString('solde2', solde);

        if (phone == null || email == null || name == null || city == null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const jail_profile()),
          );
        } else if (responseData['user']['step_vehicule_next'] == 0) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => HomeScreen(
                comesfromjail: false,
              ),
            ),
            (Route<dynamic> route) => false,
          );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RideListPage()),
          );
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const CreateCar(
                      parameter: true,
                    )),
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => HomeScreen(
                comesfromjail: false,
              ),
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
