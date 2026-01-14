import 'package:aircub/prestatire_screens/Drawer_prestatire.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:aircub/transition/notifcard.dart';
import 'package:aircub/transition/notifcationmodel.dart';
import 'package:aircub/view/global-widgets/double_click_exit.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class NotificationPage extends StatefulWidget {
  final int currentPage;
  const NotificationPage({required this.currentPage});

  @override
  _NotificationPageState createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  List<Notificationmodel> notifications = [];
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  bool loading = true;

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

  String translate(String key, Map<String, String> Arabic, Map<String, String> Eglish) {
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
    fetchNotifications();
    _loadLanguage();
  }

  Future<void> fetchNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? localId = prefs.getString('id').toString();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    final url = 'https://app.aircub.ma/api/getNotificationNotSeenByUser/$localId';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },
      );
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        setState(() {
          notifications = NotificationList.fromJson(jsonData).notifications;
        });
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      print('Error fetching notifications: $e');
    }
    setState(() => loading = false);
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return DoubleClickExit(
      message: translate('Appuyez à nouveau pour quitter', AllArabic, AllEnglish),
      screen: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: const Color(0xFF005187),
          elevation: 0,
          title: Center(
            child: Image.asset(
              "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
              height: 20,
              color: Colors.white,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.repeat, color: Color(0xFF005187)),
              onPressed: () {},
            ),
          ],
          iconTheme: const IconThemeData(color: Color(0xFF005187)),
        ),
        drawer: widget.currentPage == 0
            ? CustomDrawer(
                currentPage: 14,
              )
            : PrestataireDrawer(
                currentPage: 14,
              ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 10,
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16),
                child: Text(
                  translate("Liste de notifications", AllArabic, AllEnglish),
                  style: TextStyle(
                    fontSize: 20,
                    color: Color(0xFF005187),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Expanded(
              child: loading
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                        ],
                      ),
                    )
                  : notifications.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 120.0,
                                height: 120.0,
                                child: Image.asset(
                                  'assets/abd.png', // Replace 'your_image_asset.png' with the path to your image asset
                                  fit: BoxFit.fitWidth, // Adjust the fit as needed
                                ),
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              Text(
                                translate("Aucun service disponible", AllArabic, AllEnglish),
                              ),
                            ],
                          ),
                        )
                      : AnimatedNotificationList(notifications: notifications),
            ),
          ],
        ),
      ),
    );
  }
}
