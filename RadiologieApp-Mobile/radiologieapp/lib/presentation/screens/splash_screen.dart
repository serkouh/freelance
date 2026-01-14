import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:radiologieapp/backend/localdata.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/presentation/screens/lobby_screen.dart';
import 'package:radiologieapp/presentation/widgets/navbars/navbar.dart';
import 'package:radiologieapp/presentation/widgets/navbars/navbar2.dart';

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
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Wait for 2 seconds

    // Retrieve the value from local storage
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "${prefs.getString('token')}";
    // String? authToken = "8|KMl98f5QKBekwjtgK6YbdmowF0HWjsCs0Eim8UQZ9d6d0a34";

    try {
      print("$authToken good job code");

      final response = await http.post(
        Uri.parse('$apiurl/Auth/login_with_token'),
        body: {"token": authToken},
      );
      print("----------------------------------------------------");
      print(response.statusCode);
      print(response.body);
      jsonDecode(response.body).forEach((key, value) {
        print('$key: $value');
      });
      if ((response.statusCode == 200 || response.statusCode == 201)) {
        final responseData = json.decode(response.body);
        await localdata()
            .storeDataInSharedPreferences(response.body.toString());
        String? Role = responseData['user']['roles'][0]['name'];

        /*  final responseData = json.decode(response.body);
        //   final List<dynamic>? mediaList = responseData['user']['media'];
        String imageUrl =
            "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

        /*  if (mediaList != null && mediaList.isNotEmpty) {
          for (final media in mediaList) {
            if (media['collection_name'] == 'photo') {
              imageUrl = media['original_url'];
              break;
            }
          }
        }*/

        print("imageUrl");
        print(imageUrl);
        // String? token = responseData['token'];
        // String? googleId2 = responseData['user']['google_id'];
        String? name = responseData['user']['name'];
        String? Role = responseData['user']['roles']?[0]['name'];
        String? phone = responseData['user']['phone'];
        String? email = responseData['user']['email'];
        String? Specialite = responseData['user']['Specialite'];
        String? ID = responseData['user']['id'].toString();

        String enabaled = "";

        print('Name: $name');
        print('Phone: $phone');
        print('Email: $email');
        print('ID: $ID');
        print("rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr");
        print(enabaled);
        final prefs = await SharedPreferences.getInstance();
        // await prefs.clear();

        prefs.setString('profile', imageUrl);

        prefs.setString('phone', phone ?? '');
        prefs.setString('name', name ?? '');
        prefs.setString('email', email ?? '');
        prefs.setString('Specialite', Specialite?.toString() ?? '');
        prefs.setString('user_id', ID);
        prefs.setString('Role', Role ?? '');
*/
        if (Role != "Remplaçants") {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
                builder: (context) => CabinetMainWrapper2(
                      index: 0,
                    )),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
                builder: (context) => CabinetMainWrapper3(index: 0)),
            (route) => false,
          );
        }
      } else {
        print("salam 4 ");

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LobbyScreen()),
          (route) => false,
        );
      }
    } catch (error) {
      print("salam 5 $error");

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LobbyScreen()),
        (route) => false,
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
        color: AppColors.primaryGreen,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image(
                image: AssetImage('assets/images/brand/swap-rx_brand_logo.png'),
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
