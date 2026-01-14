import 'dart:convert';

import 'package:aircub/models/new_client/forum_aircub.dart';
import 'package:aircub/models/new_client/list_services.dart';
import 'package:aircub/prestatire_screens/P_profile.dart';
import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:aircub/screens/Contact_us.dart';
import 'package:aircub/screens/Favories_page.dart';
import 'package:aircub/screens/all_prestatire.dart';
import 'package:aircub/screens/all_services.dart';
import 'package:aircub/screens/become_pristataire.dart';
import 'package:aircub/screens/categories.dart';
import 'package:aircub/screens/chat_details.dart';
import 'package:aircub/screens/home_page.dart';
import 'package:aircub/screens/login_view.dart';
import 'package:aircub/screens/parent_chat.dart';
import 'package:aircub/screens/profile.dart';
import 'package:aircub/screens/reserved.dart';
import 'package:aircub/screens/signUp_view.dart';
import 'package:aircub/transition/NotificationPage.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:aircub/transition/notifcationmodel.dart';
import 'package:aircub/utils/logger.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flag/flag.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../models/arcive/LogIn.dart';
import '../models/new_client/AllDemandesClient.dart';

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
      full_name = (_prefs.getString('firstname') ?? '') +
          " " +
          (_prefs.getString('lastname') ?? '');
      image = _prefs.getString('image').toString();
      image = image.isEmpty || !image.startsWith('http')
          ? 'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png'
          : image;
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

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      print("i m selected");
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  Future<void> checstatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? localId = prefs.getString('id').toString();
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

  Future<int?> fetchUnreadMessagesCount() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();
      final url = 'https://app.aircub.ma/api/getCountUnseen/messages';

      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },
      );

      DevLogger.log(response.body);
      if (response.statusCode == 200) {
        int unreadMessagesCount = jsonDecode(response.body)["unseen_count"];
        return unreadMessagesCount;
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      DevLogger.log(e);
    }
    return null;
  }

  Future<int?> fetchUnreadNotifsCount() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();
      final url = 'https://app.aircub.ma/api/getCountNotificationNotSeenByUser';

      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },
      );

      DevLogger.log(response.body);
      if (response.statusCode == 200) {
        int unreadMessagesCount =
            jsonDecode(response.body)["countNotification"];
        return unreadMessagesCount;
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      DevLogger.log(e);
    }
    return null;
  }

  Future<List<String>> fetchUserRoles() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    var headers = {'Authorization': 'Bearer $authToken'};
    var uri = Uri.parse('https://app.aircub.ma/api/check-role');

    try {
      var response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        // Parse the response body
        var responseBody = json.decode(response.body);

        // Extract user roles from the response
        List<dynamic> rolesList = responseBody['roles'];

        // Convert dynamic list to a list of strings
        List<String> userRoles =
            rolesList.map((role) => role.toString()).toList();

        if (userRoles.isNotEmpty &&
            (_prefs.getString('Roles') != userRoles.join(' , '))) {
          _prefs.setString('Roles', userRoles.join(' , '));
        }

        // Return the list of user roles
        return userRoles;
      } else {
        // If request fails, print the reason phrase
        print('Failed to fetch user roles: ${response.reasonPhrase}');
        return [];
      }
    } catch (e) {
      // If an exception occurs, print the error message
      print('Error fetching user roles: $e');
      return [];
    }
  }

  @override
  void initState() {
    super.initState();
    // _loadLanguage();
    // // fetchNotifications();
    // checstatus();
    _loadLanguage();
    // fetchNotifications();
    checstatus();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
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
              backgroundColor:
                  Colors.white, // Adjust the avatar background color
              child: ClipOval(
                child: Image.network(
                  image,
                  width: 80, // Set the width to control the size of the image
                  height: 80, // Set the height to control the size of the image
                  fit: BoxFit.cover, // Adjust the BoxFit property as needed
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
                      ' (${translate('Client', AllArabic, AllEnglish)})',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                  textAlign: TextAlign.center, // Align text center
                ),
              ),
            ),

            const SizedBox(height: 10),
            const Divider(color: Colors.white),
            const SizedBox(height: 10),
            _buildSubSection(
              false,
              translate('Profil', AllArabic, AllEnglish),
              Icons.person, // Icon for Profile
              () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                String? localId = prefs.getString('id');
                if (localId != null) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => ProfilePage()),
                  );
                } else {
                  notLoggedIn(context, selectedLanguage);
                }
              },
              9,
            ),
            _buildSubSection(
                false, translate('Accueil', AllArabic, AllEnglish), Icons.home,
                () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => MyHomePage()),
              );
            }, 1),
            _buildSubSection(
                false,
                translate('Demander un service', AllArabic, AllEnglish),
                Icons.add_circle, () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              String? localId = prefs.getString('id');
              if (localId != null) {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ListBigallCategories()),
                );
              } else {
                notLoggedIn(context, selectedLanguage);
              }
            }, 13),
            _buildSubSection(
                false,
                translate('Tous les prestataires', AllArabic, AllEnglish),
                Icons.place, () {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => List_Serive_Provider(
                            id: null,
                          )));
            }, 2),
            _buildSubSection(
                false,
                translate('Mes demandes', AllArabic, AllEnglish),
                Icons.explore, () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              String? localId = prefs.getString('id');
              if (localId != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MyTabPage()),
                );
              } else {
                notLoggedIn(context, selectedLanguage);
              }
            }, 3),
            _buildSubSection(
                false,
                translate('Toute les catégories', AllArabic, AllEnglish),
                Icons.account_circle, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => AllCategories()),
              );
            }, 4),
            _buildSubSection(
              false,
              translate('Réservations', AllArabic, AllEnglish),
              Icons.calendar_today, // Icon for Reservations
              () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                String? localId = prefs.getString('id');
                if (localId != null) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Reservations()),
                  );
                } else {
                  notLoggedIn(context, selectedLanguage);
                }
              },
              10,
            ),
            _buildSubSection(
              false,
              translate('Mes favoris', AllArabic, AllEnglish),
              Icons.favorite, // Icon for Reservations
              () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                String? localId = prefs.getString('id');
                if (localId != null) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => Favories_page(
                              id: null,
                            )),
                  );
                } else {
                  notLoggedIn(context, selectedLanguage);
                }
              },
              15,
            ),
            _buildSubSection(
              false,
              translate('Messagerie', AllArabic, AllEnglish),
              Icons.mail, // Icon for Messagerie (Messaging)
              () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                String? localId = prefs.getString('id');
                if (localId != null) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => ChatListPage()),
                  );
                } else {
                  notLoggedIn(context, selectedLanguage);
                }
              },
              5,
              trailingWidget: FutureBuilder<int?>(
                future: fetchUnreadMessagesCount(),
                builder: (BuildContext context, snap) {
                  final bool _hasData =
                      snap.hasData ? snap.data != null : false;
                  if (_hasData) {
                    final count = snap.data!;
                    if (count < 1) {
                      return Container();
                    }
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.red,
                          ),
                          child: Text(
                            count.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Container();
                  }
                },
              ),
            ),
            _buildSubSection(
                false,
                translate('Contactez-nous', AllArabic, AllEnglish),
                Icons.contact_mail, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ContactUsPage()),
              );
            }, 6),
            Stack(
              children: [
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
                          builder: (context) =>
                              NotificationPage(currentPage: 0),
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
                          FutureBuilder<int?>(
                            future: fetchUnreadNotifsCount(),
                            builder: (BuildContext context, snap) {
                              final bool _hasData =
                                  snap.hasData ? snap.data != null : false;
                              if (_hasData) {
                                final count = snap.data!;
                                if (count < 1) {
                                  return Container();
                                }
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.red,
                                      ),
                                      child: Text(
                                        count.toString(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                                ;
                              } else {
                                return Container();
                              }
                            },
                          )
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
            /*_buildSubSection(
              false,
            ),*/

            _buildSubSection(
                false,
                translate('Choisir language', AllArabic, AllEnglish),
                Icons.language, () {
              _showLanguageDialog(context);
            }, 7),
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
                    AllArabic,
                    AllEnglish),
                Icons.logout, () async {
              GoogleSignInAccount? account = await GoogleSignIn().signOut();
              SharedPreferences prefs = await SharedPreferences.getInstance();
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

            if (!(roles.isEmpty || roles == '' || roles == 'null'))
              FutureBuilder<List<String>>(
                  future: fetchUserRoles(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return const SizedBox.shrink();
                    }
                    if (snap.hasData) {
                      String userRoles = '';
                      bool userIsClientOnly = false;
                      bool userIsServiceProviderOnly = false;
                      bool userIsInServiceProviderVerfication = false;
                      bool userIsBothServiceProviderAndClient = false;

                      if (snap.data!.isNotEmpty) {
                        userRoles = snap.data!.join(' , ');
                      } else {
                        userRoles = _prefs.getString('roles')?.toString() ?? '';
                      }

                      if (userRoles.isEmpty) {
                        return Container();
                      }

                      List<String> userRolesList = userRoles.split(' , ');

                      if (userRolesList.contains('User_Prestataire')) {
                        userIsInServiceProviderVerfication = true;
                      } else if (userRolesList.length == 1 &&
                          userRolesList.contains('Client')) {
                        userIsClientOnly = true;
                      } else if (userRolesList.length == 1 &&
                          userRolesList.contains('Prestataire')) {
                        userIsServiceProviderOnly = true;
                      } else if (userRolesList.contains('Client') &&
                          userRolesList.contains('Prestataire')) {
                        userIsBothServiceProviderAndClient = true;
                      }

                      return Container(
                        margin: EdgeInsets.only(right: 40, left: 40),
                        child: GestureDetector(
                          onTap: () async {
                            if (userIsInServiceProviderVerfication) {
                              showVerificationDialog(context);
                            } else if (userIsBothServiceProviderAndClient ||
                                userIsServiceProviderOnly) {
                              SharedPreferences prefs =
                                  await SharedPreferences.getInstance();
                              String? authToken = "Bearer " +
                                  prefs.getString('authToken').toString();
                              String? name =
                                  (_prefs.getString('firstname') ?? '') +
                                      " " +
                                      (_prefs.getString('lastname') ?? '');
                              String? password =
                                  prefs.getString('password').toString();
                              String? email =
                                  prefs.getString('email').toString();

                              String? localId =
                                  prefs.getString('id').toString();
                              String url =
                                  'https://app.aircub.ma/api/login-seller';

                              final Map<String, dynamic> requestData = {
                                "email": email,
                                "password": password,
                              };

                              try {
                                final response = await http.post(
                                  Uri.parse(url),
                                  body: requestData,
                                );
                                print(response.body);
                                if (response.statusCode == 200 ||
                                    response.statusCode == 201) {
                                  final Map<String, dynamic> data =
                                      json.decode(response.body);
                                  String? tokenFromResponse = data['token'];
                                  print(tokenFromResponse);
                                  prefs.setString('authToken',
                                      tokenFromResponse.toString());
                                } else {
                                  print(
                                      'Failed to send message. Status code: ${response.statusCode}');
                                  print('Response body: ${response.body}');
                                  ElegantNotification.error(
                                    animationDuration:
                                        const Duration(milliseconds: 600),
                                    width: 360,
                                    notificationPosition:
                                        NotificationPosition.bottomCenter,
                                    animation: AnimationType.fromBottom,
                                    title: const Text('Error'),
                                    description: Text(response.body),
                                    onDismiss: () {},
                                  ).show(context);
                                }
                              } catch (error) {
                                ElegantNotification.error(
                                  animationDuration:
                                      const Duration(milliseconds: 600),
                                  width: 360,
                                  notificationPosition:
                                      NotificationPosition.bottomCenter,
                                  animation: AnimationType.fromBottom,
                                  title: const Text('Error'),
                                  description: Text(error.toString()),
                                  onDismiss: () {},
                                ).show(context);
                                print('Error sending message: $error');
                              }
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        PrestataireHomepage()),
                              );
                            } else {
                              BecomePrestataire(context);
                            }
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors
                                      .black), // Optional: Add border color
                            ),
                            padding: EdgeInsets.all(8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.swap_horiz, // Switch icon
                                  color:
                                      Colors.black, // Optional: Add icon color
                                ),
                                SizedBox(width: 8),
                                Text(
                                  translate(
                                      userIsInServiceProviderVerfication
                                          ? 'En verification'
                                          : (userIsBothServiceProviderAndClient ||
                                                  userIsServiceProviderOnly)
                                              ? "Passer au Prestataire"
                                              : "Devenir prestataire",
                                      AllArabic,
                                      AllEnglish),
                                  style: TextStyle(
                                    color: Colors
                                        .black, // Optional: Add text color
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    } else {
                      return Container();
                    }
                  }),
            //!----------------------------------------------------------
            // if (!(roles.isEmpty || roles == '' || roles == 'null'))
            // Container(
            //   margin: EdgeInsets.only(right: 40, left: 40),
            //   child: GestureDetector(
            //     onTap: () async {
            //       if (roles.contains('User_Prestataire')) {
            //         showVerificationDialog(context);
            //       } else if (roles.contains('Prestataire')) {
            //         SharedPreferences prefs = await SharedPreferences.getInstance();
            //         String? authToken = "Bearer " + prefs.getString('authToken').toString();
            //         String? name = (_prefs.getString('firstname') ?? '') + " " + (_prefs.getString('lastname') ?? '');
            //         String? password = prefs.getString('password').toString();
            //         String? email = prefs.getString('email').toString();

            //         String? localId = prefs.getString('id').toString();
            //         String url = 'https://app.aircub.ma/api/login-seller';

            //         final Map<String, dynamic> requestData = {
            //           "email": email,
            //           "password": password,
            //         };

            //         try {
            //           final response = await http.post(
            //             Uri.parse(url),
            //             body: requestData,
            //           );
            //           print(response.body);
            //           if (response.statusCode == 200 || response.statusCode == 201) {
            //             final Map<String, dynamic> data = json.decode(response.body);
            //             String? tokenFromResponse = data['token'];
            //             print(tokenFromResponse);
            //             prefs.setString('authToken', tokenFromResponse.toString());
            //           } else {
            //             print('Failed to send message. Status code: ${response.statusCode}');
            //             print('Response body: ${response.body}');
            //             ElegantNotification.error(
            //               animationDuration: const Duration(milliseconds: 600),
            //               width: 360,
            //                       notificationPosition: NotificationPosition.bottomCenter,

            //               animation: AnimationType.fromBottom,
            //               title: const Text('Error'),
            //               description: Text(response.body),
            //               onDismiss: () {},
            //             ).show(context);
            //           }
            //         } catch (error) {
            //           ElegantNotification.error(
            //             animationDuration: const Duration(milliseconds: 600),
            //             width: 360,
            //                     notificationPosition: NotificationPosition.bottomCenter,

            //             animation: AnimationType.fromBottom,
            //             title: const Text('Error'),
            //             description: Text(error.toString()),
            //             onDismiss: () {},
            //           ).show(context);
            //           print('Error sending message: $error');
            //         }
            //         Navigator.pushReplacement(
            //           context,
            //           MaterialPageRoute(builder: (context) => PrestataireHomepage()),
            //         );
            //       } else {
            //         BecomePrestataire(context);
            //       }
            //     },
            //     child: Container(
            //       decoration: BoxDecoration(
            //         color: Colors.white,
            //         borderRadius: BorderRadius.circular(12),
            //         border: Border.all(color: Colors.black), // Optional: Add border color
            //       ),
            //       padding: EdgeInsets.all(8),
            //       child: Row(
            //         mainAxisAlignment: MainAxisAlignment.center,
            //         mainAxisSize: MainAxisSize.min,
            //         children: [
            //           Icon(
            //             Icons.swap_horiz, // Switch icon
            //             color: Colors.black, // Optional: Add icon color
            //           ),
            //           SizedBox(width: 8),
            //           Text(
            //             translate(
            //                 roles.contains('User_Prestataire')
            //                     ? 'En verification'
            //                     : roles.contains('Prestataire')
            //                         ? "Passer au Prestataire"
            //                         : "Devenir prestataire",
            //                 AllArabic,
            //                 AllEnglish),
            //             style: TextStyle(
            //               color: Colors.black, // Optional: Add text color
            //               fontSize: 16,
            //             ),
            //           ),
            //         ],
            //       ),
            //     ),
            //   ),
            // ),
            const SizedBox(height: 50),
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
      bool khez, String title, IconData icon, VoidCallback onTap, int chosed,
      {Widget? trailingWidget}) {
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
        if (trailingWidget != null)
          Positioned(
            right: 65.0,
            top: 0,
            bottom: 0,
            child: trailingWidget,
          ),
        Container(
          margin: EdgeInsets.only(left: 0),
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

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20.0))),
          title: Text(
            translate('Choisir une langue', AllArabic, AllEnglish),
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
                translate('Votre compte est en cours de vérification',
                    AllArabic, AllEnglish),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                translate("Merci d'avoir attendu plus longtemps", AllArabic,
                    AllEnglish),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, // background color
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
                    AllArabic,
                    AllEnglish,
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
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                      child: Text(
                        translate(
                          'Annuler',
                          AllArabic,
                          AllEnglish,
                        ),
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        // Implement your logic when the user confirms
                        Navigator.pop(context);
                        bool? retVal = await Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => BecomePristataire()));
                        DevLogger.log(
                            'User ${retVal == true ? 'DID NOT' : 'DID'} cancel data entry step');
                        //! check if user indeed uploaded their profile data
                        bool dataUploaded = retVal == true;
                        //! if so, do this
                        if (dataUploaded) {
                          makeprestataire();
                        }
                        //! if not, do nothing
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF005187),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                      child: Text(
                        translate(
                          'Oui, je confirme',
                          AllArabic,
                          AllEnglish,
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
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? name = (_prefs.getString('firstname') ?? '') +
        " " +
        (_prefs.getString('lastname') ?? '');
    String? password = prefs.getString('password').toString();
    String? email = prefs.getString('email').toString();

    String? localId = prefs.getString('id').toString();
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
          notificationPosition: NotificationPosition.bottomCenter,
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
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error sending message: $error');
      return false;
    }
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
                  backgroundColor: Colors.white, // background color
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
