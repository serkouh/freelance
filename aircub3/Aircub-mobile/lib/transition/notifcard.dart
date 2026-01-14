import 'package:aircub/models/Prestataire_new/list_accepted.dart';
import 'package:aircub/models/Prestataire_new/vergin_demands.dart';
import 'package:aircub/prestatire_screens/Calender.dart';
import 'package:aircub/prestatire_screens/Demande_pres.dart';
import 'package:aircub/prestatire_screens/ListReservation.dart';
import 'package:aircub/prestatire_screens/MesAvis.dart';
import 'package:aircub/prestatire_screens/MesClient.dart';
import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:aircub/prestatire_screens/all_cahts_prestataire.dart';
import 'package:aircub/prestatire_screens/sold_page.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:http/http.dart' as http;

import 'package:aircub/transition/notifcationmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnimatedNotificationList extends StatefulWidget {
  final List<Notificationmodel> notifications;

  AnimatedNotificationList({required this.notifications});

  @override
  _AnimatedNotificationListState createState() =>
      _AnimatedNotificationListState();
}

class _AnimatedNotificationListState extends State<AnimatedNotificationList>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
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

  String translate(String key) {
    if (selectedLanguage == "English") {
      return AllEnglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return AllArabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500), // Adjust duration as needed
    );

    _slideAnimation =
        Tween<double>(begin: 0, end: 1).animate(_animationController);

    _animationController.forward();
    _loadLanguage();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return ListView.builder(
          itemCount: widget.notifications.length,
          itemBuilder: (context, index) {
            final notification = widget.notifications[index];
            final slideValue =
                _slideAnimation.value * MediaQuery.of(context).size.width;

            return Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: Slidable(
                  key: ValueKey(index),
                  startActionPane: ActionPane(
                    motion: ScrollMotion(),
                    dismissible: DismissiblePane(onDismissed: () {
                      markNotificationAsSeen(notification.id);
                    }),
                    children: [
                      SlidableAction(
                        onPressed: (context) {
                          markNotificationAsSeen(notification.id);
                        },
                        backgroundColor: const Color.fromARGB(255, 44, 115, 46),
                        foregroundColor: Colors.white,
                        icon: Icons.done_all,
                        label: translate('Vu'),
                      ),
                    ],
                  ),
                  endActionPane: ActionPane(
                    motion: ScrollMotion(),
                    dismissible: DismissiblePane(onDismissed: () {
                      markNotificationAsSeen(notification.id);
                    }),
                    children: [
                      SlidableAction(
                        onPressed: (context) {
                          markNotificationAsSeen(notification.id);
                        },
                        backgroundColor: const Color.fromARGB(255, 44, 115, 46),
                        foregroundColor: Colors.white,
                        icon: Icons.done_all,
                        label: translate('Vu'),
                      ),
                    ],
                  ),
                  child: GestureDetector(
                    onTap: () {
                      navigate(context, notification.link);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: Color(0xFF005187)),
                        color: Colors.grey[200],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.notifications,
                              color: Color(0xFF005187),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedLanguage == "English"
                                        ? notification.contentEn
                                        : selectedLanguage == "Arabic"
                                            ? notification.contentAr
                                            : notification.contentFr,
                                    style: TextStyle(
                                      fontSize: 14, // Decreased font size
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    notification.createdAt
                                        .toString()
                                        .substring(0, 10),
                                    style: TextStyle(
                                      fontSize: 12, // Decreased font size
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )),
            );
          },
        );
      },
    );
  }

  Future<void> markNotificationAsSeen(int notificationId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    final String apiUrl =
        'https://app.aircub.ma/api/seen_Notification/$notificationId';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': authToken,
        },
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Request successful
        print('Notification marked as seen successfully');
      } else {
        // Request failed
        print(
            'Failed to mark notification as seen. Status code: ${response.statusCode}');
      }
    } catch (error) {
      // Exception occurred during API call
      print('Error: $error');
    }
  }

  void navigate(BuildContext context, String index) {
    if (index == "https://app.aircub.ma/") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PrestataireHomepage()),
      );
    } else if (index.contains("/services")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => vergin_demands()),
      );
    } else if (index.contains("/gerer-mes-prestations")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => AcceptedTasksPage()),
      );
    } else if (index.contains("/gerer-mes-reservations")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ListReservation()),
      );
    } else if (index.contains("/gerer-Calendrier")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Calender()),
      );
    } else if (index.contains("/Chat-Prestataire")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ChatListPrestatairePage()),
      );
    } else if (index.contains("/gestion-solde")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => sold_page()),
      );
    } else if (index.contains("/gerer-mes-demandes")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Demande()),
      );
    } else if (index.contains("/mes-demande")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Demande()),
      );
    } else if (index.contains("/gerer-mes-avis")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MesAvis()),
      );
    } else if (index.contains("/mes-clients")) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MesClient()),
      );
    } else {
      print(index);
    }
  }
}
