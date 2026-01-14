import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mojanah/payments/pages/jail_profile.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mojanah/backend/handlers/googleAuth.dart';
import 'package:mojanah/screens/home_screen.dart';
import 'package:mojanah/screens/login_phone_screen.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:http/http.dart' as http;

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  void initState() {
    super.initState();
    // hide the status bar
    //  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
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
          ;
        }
      } else {
        print("salam 4 ");
      }
    } catch (error) {
      print("salam 5 $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // background image
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/icons/tai.jpg'),
            fit: BoxFit.fitWidth,
          ),
        ),
        // bottom buttons for login
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  // login with phone number
                  loginByPhoneBtn(onPressed: () {
                    //   context.go('/login/phone');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPhoneScreen(),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  // login with google
                  loginWithGoogleBtn(context)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget loginWithGoogleBtn(
    BuildContext context,
  ) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () async {
          String sucess = await GoogleSignInHandler().LoginwithGoogle();
          if (sucess == '') {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
              (Route<dynamic> route) => false,
            );
            //  showDataDialog(context);
          }
          if (sucess == 'Chauffeur') {
            await GoogleSignInHandler().signOutGoogle();
            _showerror(context);
          } else if (sucess == '0') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const jail_profile(),
              ),
            );
          } else {
            await GoogleSignInHandler().signOutGoogle();
            Fluttertoast.showToast(
                msg: sucess,
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: Colors.red);
          }
        },
        style: ButtonStyle(
          padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          ),
          backgroundColor: MaterialStateProperty.all(
            Colors.white,
          ),
          foregroundColor: MaterialStateProperty.all(
            Colors.grey.shade800,
          ),
          overlayColor: MaterialStateProperty.all(
            Colors.grey.shade100,
          ),
          textStyle: MaterialStateProperty.all(
            const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
              side: const BorderSide(
                color: Colors.grey,
              ),
            ),
          ),
        ),
        // icon & text
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/images/icons/google-icon.svg',
              height: 24, // adjust size as needed
              width: 24,
              // asset name
            ),
            const SizedBox(width: 8),
            const Text('Continue with Google'),
          ],
        ),
      ),
    );
  }

  Widget loginByPhoneBtn({required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          ),
          backgroundColor:
              MaterialStateProperty.all(AppColors.primaryGreenDark),
          foregroundColor: MaterialStateProperty.all(
            Colors.white,
          ),
          textStyle: MaterialStateProperty.all(
            const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        child: const Text('Continue with phone number'),
      ),
    );
  }

  _showerror(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 0.0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 20,
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16.0),
                    topRight: Radius.circular(16.0),
                  ),
                  child: Image.asset(
                    'assets/images/logos/portrait-a-man-driving-illustration-vector-Photoroom.png-Photoroom.png', // Replace with your image asset path
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "Vous êtes un chauffeur.",
                    style: TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    " Veuillez télécharger l'application Chauffeur pour utiliser ce compte",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    GoogleSignInHandler().signOutGoogle();
                    String url = "https://mojanah.com/";
                    try {
                      await launchUrl(Uri.parse(url));
                    } catch (e) {
                      throw 'Could not launch $url';
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreenDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      'Telecharger',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        );
      },
    );
  }
}
