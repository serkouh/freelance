import 'dart:convert';

import 'package:aircub/models/Prestataire_new/list_accepted.dart';
import 'package:aircub/models/Prestataire_new/vergin_demands.dart';
import 'package:aircub/prestatire_screens/Activedays.dart';
import 'package:aircub/prestatire_screens/Calender.dart';
import 'package:aircub/prestatire_screens/Demande_pres.dart';
import 'package:aircub/prestatire_screens/ListReservation.dart';
import 'package:aircub/prestatire_screens/MesAvis.dart';
import 'package:aircub/prestatire_screens/MesClient.dart';
import 'package:aircub/prestatire_screens/P_profile.dart';
import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:aircub/prestatire_screens/all_cahts_prestataire.dart';
import 'package:aircub/transition/NotificationPage.dart';
import 'package:http/http.dart' as http;
import 'package:aircub/prestatire_screens/sold_page.dart';
import 'package:aircub/screens/login_view.dart';

import 'package:aircub/transition/drawer_tr.dart';
import 'package:aircub/transition/notifcationmodel.dart';
import 'package:flutter/material.dart';
import 'package:flag/flag.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/home_page.dart';

class PrestataireDrawer extends StatefulWidget {
  final int currentPage;
  const PrestataireDrawer({required this.currentPage});
  @override
  _PrestataireDrawerState createState() => _PrestataireDrawerState();
}

class _PrestataireDrawerState extends State<PrestataireDrawer> {
  String full_name = '';

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  String image = '';

  NotificationList listnotif = NotificationList.empty();
  void fetchNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? localId = prefs.getString('id').toString();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    final url =
        'https://app.aircub.ma/api/getNotificationNotSeenByUser/$localId';

    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );
    print(response.body);
    if (response.statusCode == 200) {
      setState(() {
        listnotif = NotificationList.fromJson(jsonDecode(response.body));
      });
    } else {
      throw Exception('Failed to load notifications');
    }
    print(listnotif);
  }

  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      full_name = (_prefs.getString('firstname') ?? '') +
          " " +
          (_prefs.getString('lastname') ?? '');
      image = _prefs.getString('image').toString();
    });
    print(image);
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  Future<void> checstatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String url = 'https://app.aircub.ma/api/user';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },
      );
      print(response.statusCode);
      if (response.statusCode == 403) {
        showbanndialog();
      } else if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        List<dynamic> mediaList = data['user']['media'] as List<dynamic>;

        String mainImage =
            'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png'; // Default image URL
        for (var media in mediaList) {
          if (media['collection_name'] == 'profile') {
            mainImage = media['original_url'];
            break;
          }
        }
        prefs.setString('image', mainImage);
      }
    } catch (e) {
      print('Error fetching notifications: $e');
    }
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    fetchNotifications();
    // showVerificationDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xFF005187), // Set the main color to blue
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
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: 15), // Add 15 paddings left and right
              child: Center(
                child: Text(
                  full_name +
                      ' (${translate('Prestataire', AllArabic, AllEnglish)})',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                  textAlign: TextAlign.center, // Align text center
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
              translate('Dashboard', AllArabic, AllEnglish),
              Icons.dashboard,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => PrestataireHomepage()),
                );
              },
              3,
            ),
            _buildSubSection(
              false,
              translate('Profile', AllArabic, AllEnglish),
              Icons.account_circle_outlined,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => PrestataireProfile()),
                );
              },
              1,
            ),
            _buildSubSection(
              false,
              translate('Réservations', AllArabic, AllEnglish),
              Icons.calendar_today_outlined,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ListReservation()),
                );
              },
              5,
            ),
            _buildSection(
              translate('Demandes', AllArabic, AllEnglish),
              Icons.home_filled,
              [
                _buildSubSection(
                  true,
                  translate('Demandes encours', AllArabic, AllEnglish),
                  Icons.add_shopping_cart,
                  () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => vergin_demands()),
                    );
                  },
                  13,
                ),
                _buildSubSection(
                  true,
                  translate('Demandes acceptées', AllArabic, AllEnglish),
                  Icons.pending_actions,
                  () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => AcceptedTasksPage()),
                    );
                  },
                  17,
                ),
              ],
            ),
            _buildSection(
              translate("Planning et Disponibilité", AllArabic,
                  AllEnglish), // Changed section title
              Icons.calendar_view_day_outlined, // Changed section icon
              [
                _buildSubSection(
                  true,
                  translate('Calendrier', AllArabic, AllEnglish),
                  Icons.event_available_outlined, // Changed icon for Plan
                  () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => Calender()),
                    );
                  },
                  2,
                ),
                _buildSubSection(
                  true,
                  translate('Disponibilité', AllArabic, AllEnglish),
                  Icons.schedule_outlined, // Changed icon for Availability
                  () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => ActiveDaysPage()),
                    );
                  },
                  10,
                ),
              ],
            ),

            /*  _buildSubSection(
              false,
              translate('Prestation', AllArabic, AllEnglish),
              Icons.explore,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ListPrestationPage()),
                );
              },
              4,
            ),*/
            _buildSection(
              translate(
                  'Finances', AllArabic, AllEnglish), // Changed section title
              Icons.attach_money, // Changed section icon
              [
                _buildSubSection(
                  true,
                  translate('Demande de retrait', AllArabic, AllEnglish),
                  Icons.add_box_outlined, // Changed icon for Demande
                  () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => Demande()),
                    );
                  },
                  7,
                ),
                _buildSubSection(
                  true,
                  translate('Solde et revenus', AllArabic, AllEnglish),
                  Icons
                      .monetization_on_outlined, // Changed icon for Solde et revenus
                  () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => sold_page()),
                    );
                  },
                  12,
                ),
              ],
            ),
            _buildSubSection(
              false,
              translate('Messagerie', AllArabic, AllEnglish),
              Icons.mail, // Icon for Messagerie (Messaging)
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ChatListPrestatairePage()),
                );
              },
              11,
            ),
            Stack(children: [
              if (widget.currentPage ==
                  14) // Show white container only for the selected option
                Positioned.fill(
                  child: Container(
                    margin: const EdgeInsets.only(
                      right: 50.0,
                      top: 3,
                      bottom: 3,
                    ), // Add margin to the right
                    decoration: BoxDecoration(
                      color: Colors.white, // Pink color
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(50.0),
                        bottomRight: Radius.circular(50.0),
                      ),
                    ),
                  ),
                ),
              Container(
                margin: EdgeInsets.only(left: 18),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NotificationPage(currentPage: 1),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_rounded,
                          color: widget.currentPage == 14
                              ? Color(0xFF005187)
                              : Colors.white,
                        ),
                        SizedBox(
                          width: 30,
                          height: 30,
                        ),
                        Text(
                          translate('Notification', AllArabic, AllEnglish),
                          style: TextStyle(
                            color: widget.currentPage == 14
                                ? Color(0xFF005187)
                                : Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        if (listnotif.count > 0)
                          Container(
                            padding: EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.red,
                            ),
                            child: Text(
                              listnotif.count.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              )
            ]),
            _buildSubSection(
              false,
              translate('Mes Clients', AllArabic, AllEnglish),
              Icons.group,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MesClient()),
                );
              },
              9,
            ),
            _buildSubSection(
              false,
              translate('Mes Avis', AllArabic, AllEnglish),
              Icons.star,
              () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MesAvis()),
                );
              },
              8,
            ),
            _buildSubSection(
                false,
                translate('Choisir language', AllArabic, AllEnglish),
                Icons.language, () {
              _showLanguageDialog(context);
            }, -1),
            _buildSubSection(
                false,
                translate('Déconnexion', AllArabic, AllEnglish),
                Icons.logout, () async {
              //GoogleSignInAccount? account = await GoogleSignIn().signOut();
              SharedPreferences prefs = await SharedPreferences.getInstance();
              prefs.clear();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => LoginView(comes: false)),
              );
            }, -1),
            const SizedBox(height: 20),
            Container(
              margin: EdgeInsets.only(right: 40, left: 40),
              child: GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => MyHomePage()),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Colors.black), // Optional: Add border color
                  ),
                  padding: EdgeInsets.all(8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.swap_horiz, // Switch icon
                        color: Colors.black, // Optional: Add icon color
                      ),
                      SizedBox(width: 8),
                      Text(
                        translate('Passer au client', AllArabic, AllEnglish),
                        style: TextStyle(
                          color: Colors.black, // Optional: Add text color
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String language, String flag, Widget child) {
    String languageCode;
    if (language == 'English') {
      languageCode = 'English';
    } else if (language == 'Arabic') {
      languageCode = 'Arabic';
    } else {
      languageCode = 'French';
    }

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
      bool khez, String title, IconData icon, VoidCallback onTap, int chosed) {
    return Stack(
      children: [
        if (widget.currentPage ==
            chosed) // Show white container only for the selected option
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.only(
                right: 50.0,
                top: 3,
                bottom: 3,
              ), // Add margin to the right
              decoration: BoxDecoration(
                color: Colors.white, // Pink color
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(50.0),
                  bottomRight: Radius.circular(50.0),
                ),
              ),
            ),
          ),
        Container(
          margin: EdgeInsets.only(left: khez ? 16 : 0),
          child: ListTile(
            title: Text(
              title,
              style: TextStyle(
                color: widget.currentPage == chosed
                    ? Color(0xFF005187) // Adjust the selected text color
                    : Colors.white,
              ),
            ),
            leading: Icon(
              icon,
              color: widget.currentPage == chosed
                  ? Color(0xFF005187) // Adjust the selected icon color
                  : Colors.white,
            ),
            onTap: onTap,
          ),
        ),
      ],
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> subSections) {
    return ExpansionTile(
      iconColor: Colors.white,
      collapsedIconColor: Colors.white,
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      leading: Icon(icon, color: Colors.white),
      children: subSections,
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20.0))),
          title: Text(translate('Choisir une langue', AllArabic, AllEnglish)),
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

  void showbanndialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          backgroundColor: Colors.red, // Changed to indicate a warning/ban
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.warning, // Changed to warning icon
                size: 50,
                color: Colors.white,
              ),
              SizedBox(height: 10),
              Text(
                "Votre compte est banni pour violation des règles.", // French ban text
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                "Merci d'avoir attendu plus longtemps",
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => LoginView(
                              comes: false,
                            )),
                  );
                },
                style: ElevatedButton.styleFrom(
                  primary: Colors.white, // background color
                ),
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: Colors.red, // Changed to indicate a warning/ban
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
