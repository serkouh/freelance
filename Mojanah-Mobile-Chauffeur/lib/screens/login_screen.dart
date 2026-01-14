import 'package:chauffeur/screens/cars/AllVoiture.dart';
import 'package:chauffeur/screens/entry.dart/jail_profile.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/screens/login_phone_screen.dart';
import 'package:chauffeur/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:chauffeur/backend/handlers/googleAuth.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // background image
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/icons/tai.jpg'),
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LoginPhoneScreen()),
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
          Map<String, String> userData =
              await GoogleSignInHandler().LoginwithGoogle();
          if (userData.isNotEmpty && userData['error'] == null) {
            if (userData['role'] == "Client") {
              _showerror(context);
            } else if (userData['phone'] == '' ||
                userData['email'] == null ||
                userData['name'] == null ||
                userData['city'] == null) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const jail_profile()),
              );
            } else if (userData['step_vehicule_next'] == '0') {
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
            GoogleSignInHandler().singout();
            if (userData['error'] != null) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(userData['error'].toString()),
                duration:
                    const Duration(seconds: 2), // Adjust the duration as needed
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ));
            } else {
              Fluttertoast.showToast(
                  msg: 'error logi with google',
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                  backgroundColor: Colors.red);
            }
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
                    'assets/images/logos/young-boy-giving-feedback-on-the-car-service-vector-Photoroom.png-Photoroom.png', // Replace with your image asset path
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "Vous êtes un client.",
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
                    " Veuillez télécharger l'application client pour utiliser ce compte",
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
                    String url =
                        "https://play.google.com/store/apps/details?id=com.mojanah.mojanah";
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

  void showDataDialog(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String googleId2 = prefs.getString('googleId2') ?? 'Not available';
    String name2 = prefs.getString('name2') ?? 'Not available';
    String email2 = prefs.getString('email2') ?? 'Not available';
    String phone2 = prefs.getString('phone2') ?? 'Not available';
    String token2 = prefs.getString('token2') ?? 'Token not available';
    String userId2 = prefs.getString('user_id2') ?? 'Not available';
    String valide2 = prefs.getString('valide2') ?? 'Not available';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Stored Data'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                _buildDataItem('Google ID', googleId2),
                _buildDataItem('Name', name2),
                _buildDataItem('Email', email2),
                _buildDataItem('Phone', phone2),
                _buildDataItem('Token', token2),
                _buildDataItem('User ID', userId2),
                _buildDataItem('Validated', valide2),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDataItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }
}
