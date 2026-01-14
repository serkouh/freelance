import 'dart:async';
import 'dart:convert';

import 'package:aircub/models/arcive/LogIn.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/screens/home_page.dart';
import 'package:aircub/src/utils/helpers/funcs.dart';
import 'package:aircub/view/global-widgets/double_click_exit.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../transition/drawer_tr.dart';

class ContactUsPage extends StatefulWidget {
  @override
  _ContactUsPageState createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController message = TextEditingController();
  String? option = null;
  Completer<GoogleMapController> _controller = Completer();

  static const LatLng _initialPosition = LatLng(35.769990, -5.814640);
  Future<void> loadSharedPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      // Retrieve values from shared preferences or use default values if not found

      emailController.text = prefs.getString('email') ?? '';
      nameController.text = (_prefs.getString('firstname') ?? '') +
          " " +
          (_prefs.getString('lastname') ?? '');
    });
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    loadSharedPrefs();
  }

  Set<Marker> _markers = {
    Marker(
      markerId: MarkerId('your_marker_id'),
      position: _initialPosition,
      infoWindow: InfoWindow(
        title: 'Your Marker Title',
        snippet: 'Your Marker Snippet',
      ),
    ),
  };
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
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
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DoubleClickExit(
      message:
          translate('Appuyez à nouveau pour quitter', AllArabic, AllEnglish),
      screen: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: Colors.transparent, // Set the main color to blue
          elevation: 0,
          title: Center(
            child: Image.asset(
              "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
              height: 20,
              color: Color(0xFF005187), // Set the text color to white
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF005187)),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.map, color: Colors.transparent),
              onPressed: () {
                /* Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MyHomePage()),
                );*/
              },
            ),
          ],
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        drawer: CustomDrawer(
          currentPage: 6,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: Center(
                      child: AutoSizeText(
                        translate('Contactez-nous', AllArabic, AllEnglish),
                        maxLines: 1,
                        minFontSize: 16,
                        style: TextStyle(
                          color: Color(0xFF005187),
                          fontSize: 24.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.0),
                  Container(
                      width: MediaQuery.of(context).size.width * 0.9,
                      child: Center(
                        child: AutoSizeText(
                          translate('Nous sommes à votre écoute 24h/24 et 7j/7',
                              AllArabic, AllEnglish),
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 14.0,
                          ),
                          textAlign: TextAlign.left,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )),
                  const SizedBox(height: 16),
                  _buildStyledTextField(
                      translate('Nom', AllArabic, AllEnglish), nameController),
                  const SizedBox(height: 16),
                  _buildStyledTextField(
                      translate('Email', AllArabic, AllEnglish),
                      emailController),
                  const SizedBox(height: 16),
                  _buildStyledDropdownButtonFormField(),
                  const SizedBox(height: 16),
                  _buildStyledTextField(
                      translate('Message', AllArabic, AllEnglish), message,
                      maxLines: 4),
                  const SizedBox(height: 16),
                  _buildStyledButton(
                      translate('Envoyer', AllArabic, AllEnglish),
                      onPressed: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    String? localId = prefs.getString('id');
                    if (localId != null) {
                      createPrestatire();
                    } else {
                      notLoggedIn(context, selectedLanguage);
                    }
                  }),
                  const SizedBox(height: 16),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(
                      thickness: 1,
                      color: Color(0xFF005187),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionTitle(translate(
                          'Informations de contact', AllArabic, AllEnglish)),
                      const SizedBox(height: 24),
                      // Container(
                      //     decoration: BoxDecoration(
                      //       border: Border.all(
                      //         color: Color(0xFF005187), // Set the border color to blue
                      //         width: 2,
                      //       ),
                      //       borderRadius: BorderRadius.circular(10),
                      //     ),
                      //     padding: const EdgeInsets.only(left: 16, right: 16),
                      //     child: _buildContactInfoTile(Icons.phone, '+1 234 567 890')),
                      // SizedBox(
                      //   height: 20,
                      // ),
                      Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Color(
                                  0xFF005187), // Set the border color to blue
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.only(left: 16, right: 16),
                          child: _buildContactInfoTile(
                              Icons.email, 'contact.aircub@gmail.com')),
                      const SizedBox(height: 20),
                      Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Color(
                                  0xFF005187), // Set the border color to blue
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.only(left: 16, right: 16),
                          child: _buildContactInfoTile(
                              Icons.home, '20 Rue Cadi Ayyad 1 ETG Port 2')),
                      SizedBox(
                        height: 10,
                      ),
                      /*    const SizedBox(height: 16),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(
                          thickness: 1,
                          color: Color(0xFF005187),
                        ),
                      ),
                      const SizedBox(height: 16),*/
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 10),
                        //  padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Color(0xFF005187),
                            width: 2,
                          ), // Set blue border color
                          borderRadius: BorderRadius.only(
                            topLeft:
                                Radius.circular(15), // Top-left border radius
                            topRight:
                                Radius.circular(15), // Top-right border radius
                          ),
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 14),
                            _buildSectionTitle(
                                translate('Bureau', AllArabic, AllEnglish)),
                            const SizedBox(height: 14),
                            Container(
                                height: 250,
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: Color(0xFF005187),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                child: GoogleMap(
                                  mapType: MapType.normal,
                                  markers: _markers,
                                  initialCameraPosition: CameraPosition(
                                    target: _initialPosition,
                                    zoom: 14,
                                  ),
                                  onMapCreated:
                                      (GoogleMapController controller) {
                                    _controller.complete(controller);
                                  },
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStyledTextField(
      String labelText, TextEditingController controller,
      {int? maxLines}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: labelText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildStyledDropdownButtonFormField() {
    return DropdownButtonFormField<String>(
      items: ['Support commercial', 'Support technique', 'Support client']
          .map((type) => DropdownMenuItem<String>(
                child: Text(type),
                value: type,
              ))
          .toList(),
      decoration: InputDecoration(
        labelText: translate('Type', AllArabic, AllEnglish),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
      onChanged: (value) {
        setState(() {
          option = value;
        });
      },
    );
  }

  Widget _buildStyledButton(String label, {VoidCallback? onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF005187), // Set the button color to blue
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        minimumSize: const Size(double.infinity, 50),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF005187), // Set the text color to blue
        ),
      ),
    );
  }

  Widget _buildContactInfoTile(IconData icon, String text) {
    return ListTile(
      leading: Icon(
        icon,
        color: Color(0xFF005187), // Set the icon color to blue
      ),
      title: Text(text),
    );
  }

  Future<void> createPrestatire() async {
    String apiUrl = 'https://app.aircub.ma/api/contact-message';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? id = prefs.getString('id').toString();
    String? Prenom = prefs.getString('lastname').toString();

    Map<String, dynamic> requestBody = {
      "name": nameController.text,
      "type": option,
      "email": emailController.text,
      "message": message.text
    };
    requestBody.forEach((key, value) {
      print('$key: $value');
    });
    final http.Response response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Reservation successful');
      ElegantNotification.success(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: Text(translate('Succès', AllArabic, AllEnglish)),
        description:
            Text(translate('votre message est envoyé', AllArabic, AllEnglish)),
        onDismiss: () {},
      ).show(context);
    } else {
      print('Error: ${response.body}');
      final data = jsonDecode(response.body);
      final errorText = (data as Map).keys.contains('error')
          ? await FuncsHelper.googleTranslate(data['error'], ignoreFr: false)
          : translate(
              "Une erreur inattendue s'est produite, réessayez plus tard",
              AllArabic,
              AllEnglish);
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: Text(translate('Erreur', AllArabic, AllEnglish)),
        description: Text(errorText),
        onDismiss: () {},
      ).show(context);
    }
  }
}
