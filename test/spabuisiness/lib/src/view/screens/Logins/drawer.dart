import 'dart:convert';
import 'dart:io';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flag/flag.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/state/providers/settings/selected_lang_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/Profile.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Logins/login_view.dart';
import 'package:spabuisiness/src/view/screens/Peaple/ListStaff.dart';
import 'package:spabuisiness/src/view/screens/Peaple/edit_availability.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staff_class.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Services/ServiceList.dart';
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
  // late SharedPreferences _prefs;
  String selectedLanguage = '';
  String image = defaultProfileImage;
  bool loggedIn = false;
  String roles = '';

  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   String? localId = _prefs.getString('id');
  //   if (localId != null) {
  //     loggedIn = true;
  //   }

  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
  //     full_name = FuncHelpers.capitalizeString(Prefs.getUserName());
  //     image = Prefs.getUserImage().startsWith('http') ? Prefs.getUserImage() : defaultProfileImage;
  //     roles = _prefs.getString('roles').toString();
  //     print(roles);
  //   });
  // }

  // Future<void> _saveLanguage(String language) async {
  //   setState(() {
  //     selectedLanguage = language;
  //   });
  //   context.read<SelectedLangProvider>().changeLang(language);
  // }

  // String translate(String key) {
  //   if (selectedLanguage == "English") {
  //     return AllEnglish[key] ?? key;
  //   } else if (selectedLanguage == "Arabic") {
  //     print("i m selected");
  //     return AllArabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  void initDrawerData() {
    // setState(() {
    full_name = FuncHelpers.capitalizeString(Prefs.getUserName());
    image = Prefs.getUserImage();

    if (Prefs.getAuthToken().isNotEmpty) {
      loggedIn = true;
    }
    // });
  }

  @override
  void initState() {
    super.initState();
    initDrawerData();
    // _loadLanguage();
  }

  Future<StaffMember?> fetchSalonStaff(int userId, String role) async {
    try {
      List<StaffAvailability> parseStaffAvailabilities(String jsonStr) {
        final List<dynamic> parsedList = json.decode(jsonStr);
        return parsedList
            .map((json) => StaffAvailability.fromJson(json))
            .toList();
      }

      final url = Uri.parse('$apiurl/api/getSalonByUserId');
      final response = await http.post(
        url,
        body: jsonEncode({
          'user_id': userId,
          'role': role,
        }),
        headers: {
          'Content-Type': 'application/json',
        },
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> staffData = responseData['salon_staff'];

        final staffJson = staffData.firstWhere(
            (element) => element['user_id'].toString() == userId.toString());

        // DevLogger.log(staffJson.toString());
        final user = staffJson['user'];
        List<dynamic> mediaList = user['media'] as List<dynamic>;
        String mainImage =
            mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

        return StaffMember(
          idsalon: user['salon_user'][0]['salon_id'].toString(),
          availability:
              parseStaffAvailabilities(jsonEncode(user['staff_availability'])),
          id: user['id'].toString(),
          avatarUrl: mainImage,
          name: user['name'],
          role: user['role'],
          email: user['email'],
          phoneNumber: user['phone_number'] ?? '',
          onEditPressed: () {
            print('Edit button pressed');
          },
        );
      } else {
        throw Exception('Failed to fetch salon staff');
      }
    } catch (e) {
      DevLogger.log(e.toString());
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    DevLogger.log(image);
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
        child: Column(
          children: [
            DrawerHeader(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SizedBox(height: 20),
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: image.startsWith('http')
                          ? Image.network(
                              image,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, _, __) {
                                return Image.network(
                                  defaultProfileImage,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                );
                              },
                            )
                          : Image.file(
                              File(image),
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (context, _, __) {
                                return Image.network(
                                  defaultProfileImage,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Center(
                    child: Text(
                      full_name,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  const Divider(
                    color: Colors.white,
                    height: 0,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  _buildSubSection(
                    false,
                    ('Tableau de bord').tr(context),
                    Icons.dashboard,
                    () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => dashboard()),
                      );
                    },
                    7,
                  ),
                  if ((Prefs.getUserRole().toLowerCase()) == 'staff')
                    FutureBuilder(
                      future: fetchSalonStaff(
                          int.parse(Prefs.getUserId()), Prefs.getUserRole()),
                      builder: (context, snap) {
                        if (snap.hasData && snap.data != null) {
                          return _buildSubSection(
                            false,
                            ('Disponibilite').tr(context),
                            Icons.timelapse_rounded,
                            () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditSchedulePage(
                                    staff: snap.data!,
                                    fromDrawer: true,
                                  ),
                                ),
                              );
                            },
                            10,
                          );
                        } else {
                          return _buildSubSection(
                            false,
                            ('Disponibilite').tr(context),
                            Icons.timelapse_rounded,
                            () {},
                            10,
                          );
                        }
                      },
                    ),
                  if ((Prefs.getUserRole().toLowerCase() ?? '') == 'spa owner')
                    _buildSubSection(
                      false,
                      ('Liste des salons').tr(context),
                      Icons.store,
                      () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => ListSalons()),
                        );
                      },
                      2,
                    ),
                  if ((Prefs.getUserRole().toLowerCase() ?? '') == 'spa owner')
                    _buildSubSection(
                      false,
                      ('Liste du personnel').tr(context),
                      Icons.group,
                      () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => ListStaff()),
                        );
                      },
                      1,
                    ),
                  if ((Prefs.getUserRole()?.toLowerCase() ?? '') == 'spa owner')
                    _buildSubSection(
                      false,
                      ('Liste des services').tr(context),
                      Icons.event,
                      () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ServiceList()),
                        );
                      },
                      0,
                    ),
                  _buildSubSection(
                    false,
                    ('Réservations').tr(context),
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
                    ('Calendrier').tr(context),
                    Icons.calendar_today,
                    () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => Calender()),
                      );
                    },
                    4,
                  ),
                  if ((Prefs.getUserRole().toLowerCase()) == 'spa owner')
                    _buildSubSection(
                      false,
                      ('Messagerie').tr(context),
                      Icons.message,
                      () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ChatListPage()),
                        );
                      },
                      5,
                    ),
                  _buildSubSection(
                    false,
                    ('Profil').tr(context),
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
                    ('Choisir la langue').tr(context),
                    Icons.language,
                    () {
                      _showLanguageDialog(context);
                    },
                    -1,
                  ),
                  _buildSubSection(
                      false,
                      (loggedIn ? 'Déconnexion' : "Connextion").tr(context),
                      Icons.logout, () async {
                    await GoogleSignIn().signOut();
                    String selectedLanguage = Prefs.loadLanguage();

                    // Clear SharedPreferences
                    Prefs.clearAllData();

                    // Set the selected language back
                    Prefs.saveLanguage(selectedLanguage);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => LoginView(comes: false)),
                    );
                  }, 8),
                ],
              ),
            ),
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
        context.read<SelectedLangProvider>().changeLang(language);
        Navigator.pop(context);
        // _saveLanguage(languageCode);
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
          if (context.read<SelectedLangProvider>().selectedLanguage == language)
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
            ('Choisir une langue').tr(context),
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
                ('Votre compte est en cours de vérification').tr(context),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                ("Merci d'avoir attendu plus longtemps").tr(context),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                // style: ElevatedButton.styleFrom(
                //   primary: Colors.white, // background color
                // ),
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
                  ('Confirmez-vous votre souhait de devenir vendeur ?')
                      .tr(context),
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
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                      child: Text(
                        ('Annuler').tr(context),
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
                        backgroundColor: Color(0xFF005187),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                      child: Text(
                        ('Oui, je confirme').tr(context),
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
        // _prefs.setString('roles', 'User_Prestataire');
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
