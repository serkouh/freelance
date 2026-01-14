import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flag/flag.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/Screens/Dashboard/Profile.dart';
import 'package:spabuisiness/Screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/Screens/Logins/login_view.dart';
import 'package:spabuisiness/Screens/Peaple/ListStaff.dart';
import 'package:spabuisiness/Screens/Services/ServiceList.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

import '../Chats/parent_chat.dart';
import '../Reservations/Calender.dart';
import '../Reservations/List_reservations.dart';
import '../Salons/ListSalon.dart';

class CustomDrawer extends StatefulWidget {
  final int currentPage;
  const CustomDrawer({required this.currentPage});
  @override
  _CustomDrawerState createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  String full_name = '';
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  String image = '';
  bool loggedIn = false;
  String roles = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    String? localId = _prefs.getString('id');
    if (localId != null) {
      loggedIn = true;
    }
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      full_name = (_prefs.getString('name') ?? '');
      image = _prefs.getString('image').toString();
      roles = _prefs.getString('roles').toString();
      print(roles);
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(String key) {
    if (selectedLanguage == "English") {
      return AllEnglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      print("i m selected");
      return AllArabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xFF005187),
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(40.0),
            bottomRight: Radius.circular(40.0),
          ),
        ),
        child: ListView(
          children: <Widget>[
            SizedBox(height: 20),
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              child: ClipOval(
                child: Image.network(
                  image,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                full_name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            const Divider(color: Colors.white),
            SizedBox(
              height: 10,
            ),
            _buildSubSection(
              false,
              translate('Tableau de bord'),
              Icons.dashboard,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => dashboard()),
                );
              },
              7,
            ),
            _buildSubSection(
              false,
              translate('Liste des salons'),
              Icons.store,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ListSalons()),
                );
              },
              2,
            ),
            _buildSubSection(
              false,
              translate('Liste du personnel'),
              Icons.group,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ListStaff()),
                );
              },
              1,
            ),
            _buildSubSection(
              false,
              translate('Liste des services'),
              Icons.event,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ServiceList()),
                );
              },
              0,
            ),
            _buildSubSection(
              false,
              translate('Réservations'),
              Icons.book,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => Booked()),
                );
              },
              3,
            ),
            _buildSubSection(
              false,
              translate('Calendrier'),
              Icons.calendar_today,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => Calender()),
                );
              },
              4,
            ),
            _buildSubSection(
              false,
              translate('Profil'),
              Icons.person,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ProfilePage()),
                );
              },
              6,
            ),
            _buildSubSection(
              false,
              translate('Messagerie'),
              Icons.message,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ChatListPage()),
                );
              },
              5,
            ),
            _buildSubSection(
              false,
              translate('Choisir la langue'),
              Icons.language,
              () {
                _showLanguageDialog(context);
              },
              -1,
            ),
            _buildSubSection(
                false,
                translate(
                  loggedIn
                      ? 'Déconnexion'
                      : selectedLanguage == "English"
                          ? "Sign In"
                          : selectedLanguage == "Arabic"
                              ? "تسجيل الدخول"
                              : "Connexion",
                ),
                Icons.logout, () async {
              await GoogleSignIn().signOut();
              String selectedLanguage =
                  _prefs.getString('selectedLanguage') ?? 'Frensh';

// Clear SharedPreferences
              _prefs.clear();

// Set the selected language back
              _prefs.setString('selectedLanguage', selectedLanguage);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => LoginView(comes: false)),
              );
            }, 8),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String language, String flag, Widget child) {
    String languageCode;
    String showlanguage = '';
    if (language == 'English') {
      showlanguage = selectedLanguage == 'Arabic'
          ? "الإنجليزية"
          : selectedLanguage == 'English'
              ? language
              : "Anglais";
      languageCode = 'English';
    } else if (language == 'Arabic') {
      showlanguage = selectedLanguage == 'Arabic'
          ? "العربية"
          : selectedLanguage == 'English'
              ? language
              : "Arabe";

      languageCode = 'Arabic';
    } else {
      showlanguage = selectedLanguage == 'Arabic'
          ? "الفرنسية"
          : selectedLanguage == 'English'
              ? language
              : "Français";
      languageCode = 'French';
    }
    print(showlanguage);
    return SimpleDialogOption(
      onPressed: () {
        Navigator.pop(context);
        _saveLanguage(languageCode);
      },
      child: Row(
        children: [
          Container(
            margin: EdgeInsets.only(right: 10),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
            ),
            child: child,
          ),
          Text(language),
          SizedBox(
            width: 20,
          ),
          if (selectedLanguage == language)
            Icon(
              Icons.check,
              color: Colors.pink,
            ),
        ],
      ),
    );
  }

  Widget _buildSubSection(
    bool active,
    String title,
    IconData icon,
    VoidCallback onTap,
    int index,
  ) {
    bool current = widget.currentPage == index;
    return Stack(
      children: [
        if (current)
          Positioned(
            left: 0,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),
            ),
          ),
        ListTile(
          title: Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  color: current ? Color(0xFF005187) : Colors.white,
                ),
              ),
              Spacer(),
              if (current)
                Icon(Icons.arrow_forward_ios,
                    color: Color(0xFF005187), size: 20),
            ],
          ),
          leading: Icon(
            icon,
            color: current ? Color(0xFF005187) : Colors.white,
          ),
          onTap: onTap,
        ),
      ],
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20.0))),
          title: Text(
            translate('Choisir une langue'),
          ),
          children: [
            _buildLanguageOption(
              'English',
              '🇺🇸',
              Flag.fromCode(
                FlagsCode.US,
                height: 20,
                width: 30,
                fit: BoxFit.fill,
              ),
            ),
            _buildLanguageOption(
              'Arabic',
              '🇦🇪',
              Flag.fromCode(
                FlagsCode.MA,
                height: 20,
                width: 30,
                fit: BoxFit.fill,
              ),
            ),
            _buildLanguageOption(
              'French',
              '🇫🇷',
              Container(
                width: 30,
                child: Flag.fromCode(
                  FlagsCode.FR,
                  height: 20,
                  width: 30,
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void showVerificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          backgroundColor: Color(0xFF005187),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_user,
                size: 50,
                color: Colors.white,
              ),
              SizedBox(height: 10),
              Text(
                translate(
                  'Votre compte est en cours de vérification',
                ),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                translate(
                  "Merci d'avoir attendu plus longtemps",
                ),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  primary: Colors.white, // background color
                ),
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: Color(0xFF005187), // text color
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void BecomePrestataire(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          backgroundColor: Colors.white,
          content: Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_user,
                  size: 50,
                  color: Color(0xFF005187),
                ),
                SizedBox(height: 20),
                Text(
                  translate(
                    'Confirmez-vous votre souhait de devenir vendeur ?',
                  ),
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        primary: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                      child: Text(
                        translate(
                          'Annuler',
                        ),
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // Implement your logic when the user confirms
                        Navigator.pop(context);
                        makeprestataire();
                      },
                      style: ElevatedButton.styleFrom(
                        primary: Color(0xFF005187),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                      child: Text(
                        translate(
                          'Oui, je confirme',
                        ),
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future makeprestataire() async {
    print('sending message');
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? password = prefs.getString('password').toString();
    String? email = prefs.getString('email').toString();

    String url = 'https://app.aircub.ma/api/login-seller';

    final Map<String, dynamic> requestData = {
      "email": email,
      "password": password,
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        /* headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },*/
        body: requestData,
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        roles.contains('User_Prestataire');
        roles = 'User_Prestataire';
        _prefs.setString('roles', 'User_Prestataire');
        setState(() {});
        showVerificationDialog(context);
      } else {
        print('Failed to send message. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        return false;
      }
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error sending message: $error');
      return false;
    }
  }
}
