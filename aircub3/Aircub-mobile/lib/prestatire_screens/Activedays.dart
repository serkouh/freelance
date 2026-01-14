import 'dart:convert';

import 'package:aircub/prestatire_screens/Drawer_prestatire.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:http/http.dart' as http;

import '../transition/drawer_tr.dart';

class ActiveDaysPage extends StatefulWidget {
  @override
  _ActiveDaysPageState createState() => _ActiveDaysPageState();
}

class _ActiveDaysPageState extends State<ActiveDaysPage> {
  List<String> daysOfWeek = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche'
  ];
  bool lundi = false;
  bool mardi = false;
  bool mercredi = false;
  bool jeudi = false;
  bool vendredi = false;
  bool samedi = false;
  bool dimanche = false;
  bool change = false;
  Map<String, bool> activeDaysMap = {
    'Lundi': false,
    'Mardi': false,
    'Mercredi': false,
    'Jeudi': false,
    'Vendredi': false,
    'Samedi': false,
    'Dimanche': false,
  };
  bool yourBoolValue = false;
////////////////////////////////////////////////////////////////////

  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/prestataire';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },

//  body: jsonEncode(requestBody),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> apiResponse = {};

      apiResponse = jsonDecode(response.body);
      print(apiResponse['availability_days']);

      if ((apiResponse['availability_days'] ?? [] as List).contains('0')) {
        lundi = true;
      }
      if ((apiResponse['availability_days'] ?? [] as List).contains('1')) {
        mardi = true;
      }
      if ((apiResponse['availability_days'] ?? [] as List).contains('2')) {
        mercredi = true;
      }
      if ((apiResponse['availability_days'] ?? [] as List).contains('3')) {
        jeudi = true;
      }
      if ((apiResponse['availability_days'] ?? [] as List).contains('4')) {
        vendredi = true;
      }
      if ((apiResponse['availability_days'] ?? [] as List).contains('5')) {
        samedi = true;
      }
      if ((apiResponse['availability_days'] ?? [] as List).contains('6')) {
        dimanche = true;
      }
      setState(() {});
    } else {
      print('Error: ${response.body}');
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(" ${response.body}"),
        onDismiss: () {},
      ).show(context);
    }
  }

  Map<DateTime, List<dynamic>> events = {
    DateTime(2024, 1, 15): ['Task 1'],
    DateTime(2024, 1, 20): ['Task 2', 'Task 3'],
    DateTime(2024, 1, 25): ['Task 4'],
    DateTime(2024, 1, 30): ['Task 5'],
    DateTime(2024, 2, 5): ['Task 6'],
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
  void initState() {
    // TODO: implement initState
    super.initState();
    updatePrestataire();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        title: Text(
          translate('Gestion Disponibilité', AllArabic, AllEnglish),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      drawer: PrestataireDrawer(currentPage: 10),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 30,
            ),
            Container(
                padding: EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Color(0xFF005187)),
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 5,
                      blurRadius: 7,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      /*   SizedBox(height: 10),
                      Text(
                        translate(
                            'Choisissez les jours où vous serez disponible',
                            AllArabic,
                            AllEnglish),
                        style: TextStyle(fontSize: 15),
                      ),*/
                      SizedBox(height: 20),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                                onTap: () {
                                  setState(() {
                                    lundi = !lundi;
                                    change = true;
                                  });
                                },
                                child: Container(
                                    width: 120,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: lundi
                                          ? Color(0xFF005187)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: lundi
                                          ? [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.5),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ]
                                          : [],
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          translate(
                                              'Lundi', AllArabic, AllEnglish),
                                          style: TextStyle(
                                            color: lundi
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Theme(
                                          data: ThemeData(
                                            unselectedWidgetColor: Color(
                                                0xFF005187), // Icon color when unchecked
                                          ),
                                          child: Checkbox(
                                            value: lundi,
                                            onChanged: (value) {
                                              setState(() {
                                                lundi = value!;
                                                change = true;
                                              });
                                            },
                                            activeColor: Colors
                                                .white, // Checkbox color when checked
                                            checkColor: Color(
                                                0xFF005187), // Icon color when checked
                                          ),
                                        ),
                                      ],
                                    ))),
                            SizedBox(
                              width: 10,
                            ),
                            GestureDetector(
                                onTap: () {
                                  setState(() {
                                    mardi = !mardi;
                                    change = true;
                                  });
                                },
                                child: Container(
                                    width: 120,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: mardi
                                          ? Color(0xFF005187)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: mardi
                                          ? [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.5),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ]
                                          : [],
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          translate(
                                              'Mardi', AllArabic, AllEnglish),
                                          style: TextStyle(
                                            color: mardi
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Theme(
                                          data: ThemeData(
                                            unselectedWidgetColor: Color(
                                                0xFF005187), // Icon color when unchecked
                                          ),
                                          child: Checkbox(
                                            value: mardi,
                                            onChanged: (value) {
                                              setState(() {
                                                mardi = value!;
                                                change = true;
                                              });
                                            },
                                            activeColor: Colors
                                                .white, // Checkbox color when checked
                                            checkColor: Color(
                                                0xFF005187), // Icon color when checked
                                          ),
                                        ),
                                      ],
                                    ))),
                          ]),
                      SizedBox(
                        height: 10,
                      ),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                                onTap: () {
                                  setState(() {
                                    mercredi = !mercredi;
                                    change = true;
                                  });
                                },
                                child: Container(
                                    width: 120,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: mercredi
                                          ? Color(0xFF005187)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: mercredi
                                          ? [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.5),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ]
                                          : [],
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          translate('Mercredi', AllArabic,
                                              AllEnglish),
                                          style: TextStyle(
                                            color: mercredi
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Theme(
                                          data: ThemeData(
                                            unselectedWidgetColor: Color(
                                                0xFF005187), // Icon color when unchecked
                                          ),
                                          child: Checkbox(
                                            value: mercredi,
                                            onChanged: (value) {
                                              setState(() {
                                                mercredi = value!;
                                                change = true;
                                              });
                                            },
                                            activeColor: Colors
                                                .white, // Checkbox color when checked
                                            checkColor: Color(
                                                0xFF005187), // Icon color when checked
                                          ),
                                        ),
                                      ],
                                    ))),
                            SizedBox(
                              width: 10,
                            ),
                            GestureDetector(
                                onTap: () {
                                  setState(() {
                                    jeudi = !jeudi;
                                    change = true;
                                  });
                                },
                                child: Container(
                                    width: 120,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: jeudi
                                          ? Color(0xFF005187)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: jeudi
                                          ? [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.5),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ]
                                          : [],
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          translate(
                                              'Jeudi', AllArabic, AllEnglish),
                                          style: TextStyle(
                                            color: jeudi
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Theme(
                                          data: ThemeData(
                                            unselectedWidgetColor: Color(
                                                0xFF005187), // Icon color when unchecked
                                          ),
                                          child: Checkbox(
                                            value: jeudi,
                                            onChanged: (value) {
                                              setState(() {
                                                jeudi = value!;
                                                change = true;
                                              });
                                            },
                                            activeColor: Colors
                                                .white, // Checkbox color when checked
                                            checkColor: Color(
                                                0xFF005187), // Icon color when checked
                                          ),
                                        ),
                                      ],
                                    ))),
                          ]),
                      SizedBox(
                        height: 10,
                      ),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                                onTap: () {
                                  setState(() {
                                    vendredi = !vendredi;
                                    change = true;
                                  });
                                },
                                child: Container(
                                    width: 120,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: vendredi
                                          ? Color(0xFF005187)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: vendredi
                                          ? [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.5),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ]
                                          : [],
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          translate('Vendredi', AllArabic,
                                              AllEnglish),
                                          style: TextStyle(
                                            color: vendredi
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Theme(
                                          data: ThemeData(
                                            unselectedWidgetColor: Color(
                                                0xFF005187), // Icon color when unchecked
                                          ),
                                          child: Checkbox(
                                            value: vendredi,
                                            onChanged: (value) {
                                              setState(() {
                                                vendredi = value!;
                                                change = true;
                                              });
                                            },
                                            activeColor: Colors
                                                .white, // Checkbox color when checked
                                            checkColor: Color(
                                                0xFF005187), // Icon color when checked
                                          ),
                                        ),
                                      ],
                                    ))),
                            SizedBox(
                              width: 10,
                            ),
                            GestureDetector(
                                onTap: () {
                                  setState(() {
                                    samedi = !samedi;
                                    change = true;
                                  });
                                },
                                child: Container(
                                    width: 120,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: samedi
                                          ? Color(0xFF005187)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: samedi
                                          ? [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.5),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ]
                                          : [],
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          translate(
                                              'Samedi', AllArabic, AllEnglish),
                                          style: TextStyle(
                                            color: samedi
                                                ? Colors.white
                                                : Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Theme(
                                          data: ThemeData(
                                            unselectedWidgetColor: Color(
                                                0xFF005187), // Icon color when unchecked
                                          ),
                                          child: Checkbox(
                                            value: samedi,
                                            onChanged: (value) {
                                              setState(() {
                                                samedi = value!;
                                                change = true;
                                              });
                                            },
                                            activeColor: Colors
                                                .white, // Checkbox color when checked
                                            checkColor: Color(
                                                0xFF005187), // Icon color when checked
                                          ),
                                        ),
                                      ],
                                    ))),
                          ]),
                      SizedBox(
                        height: 10,
                      ),
                      GestureDetector(
                          onTap: () {
                            setState(() {
                              dimanche = !dimanche;
                              change = true;
                            });
                          },
                          child: Container(
                              width: 120,
                              height: 40,
                              decoration: BoxDecoration(
                                color:
                                    dimanche ? Color(0xFF005187) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: dimanche
                                    ? [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.5),
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                          offset: Offset(0, 2),
                                        ),
                                      ]
                                    : [],
                                border: Border.all(
                                  color: Colors.grey.withOpacity(0.5),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    translate(
                                        'Dimanche', AllArabic, AllEnglish),
                                    style: TextStyle(
                                      color: dimanche
                                          ? Colors.white
                                          : Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Theme(
                                    data: ThemeData(
                                      unselectedWidgetColor: Color(
                                          0xFF005187), // Icon color when unchecked
                                    ),
                                    child: Checkbox(
                                      value: dimanche,
                                      onChanged: (value) {
                                        setState(() {
                                          dimanche = value!;
                                          change = true;
                                        });
                                      },
                                      activeColor: Colors
                                          .white, // Checkbox color when checked
                                      checkColor: Color(
                                          0xFF005187), // Icon color when checked
                                    ),
                                  ),
                                ],
                              ))),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          if (change) {
                            String apiUrl =
                                'https://app.aircub.ma/api/prestataire/update/dispo';
                            print(apiUrl);

                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            String? authToken = "Bearer " +
                                prefs.getString('authToken').toString();

                            List<int> resultList = [];

                            // Loop through the boolean variables
                            for (int i = 0; i < 7; i++) {
                              switch (i) {
                                case 0:
                                  if (lundi) resultList.add(i);
                                  break;
                                case 1:
                                  if (mardi) resultList.add(i);
                                  break;
                                case 2:
                                  if (mercredi) resultList.add(i);
                                  break;
                                case 3:
                                  if (jeudi) resultList.add(i);
                                  break;
                                case 4:
                                  if (vendredi) resultList.add(i);
                                  break;
                                case 5:
                                  if (samedi) resultList.add(i);
                                  break;
                                case 6:
                                  if (dimanche) resultList.add(i);
                                  break;
                              }
                            }

                            Map<String, dynamic> requestBody = {
                              "availability_days": resultList
                            };
                            requestBody.forEach((key, value) {
                              print('$key: $value');
                            });
                            final http.Response response = await http.put(
                              Uri.parse(apiUrl),
                              headers: {
                                'Content-Type': 'application/json',
                                'Authorization': '$authToken',
                              },
                              body: jsonEncode(requestBody),
                            );
                            print("status code " +
                                response.statusCode.toString());
                            print(response.body);
                            if (response.statusCode == 200 ||
                                response.statusCode == 201) {
                              print('Reservation successful');
                              ElegantNotification.success(
                                animationDuration:
                                    const Duration(milliseconds: 600),
                                width: 360,
                                notificationPosition:
                                    NotificationPosition.bottomCenter,
                                animation: AnimationType.fromBottom,
                                title: const Text('Success'),
                                description: const Text('mise a our sucess'),
                                onDismiss: () {},
                              ).show(context);
                            } else {
                              print('Error: ${response.body}');
                              ElegantNotification.error(
                                animationDuration:
                                    const Duration(milliseconds: 600),
                                width: 360,
                                notificationPosition:
                                    NotificationPosition.bottomCenter,
                                animation: AnimationType.fromBottom,
                                title: const Text('Error'),
                                description: Text(" ${response.body}"),
                                onDismiss: () {},
                              ).show(context);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          primary: change ? Color(0xFF005187) : Colors.grey,
                        ),
                        child: Text(
                          translate('Enregistrer', AllArabic, AllEnglish),
                          style: TextStyle(
                            color: change ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ])),
            SizedBox(height: 30),
            /* Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                child: Divider(
                  thickness: 1,
                  color: Color(0xFF005187),
                ),
              ),
            ),*/
          ],
        ),
      ),
    );
  }

  Widget _buildDayCheckbox(String day) {
    return Expanded(
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: activeDaysMap[day]! ? Color(0xFF005187) : Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.all(5),
        child: InkWell(
          onTap: () {
            setState(() {
              activeDaysMap[day] = !activeDaysMap[day]!;
            });
          },
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                fontSize: 16,
                color: activeDaysMap[day]! ? Colors.white : Colors.black,
                fontWeight:
                    activeDaysMap[day]! ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Map<DateTime, List<dynamic>>> getEventsForDate(
      Map<DateTime, List<dynamic>> events, DateTime targetDate) {
    List<Map<DateTime, List<dynamic>>> result = [];

    events.forEach((eventDate, tasks) {
      if (eventDate.toString().substring(0, 10) ==
          targetDate.toString().substring(0, 10)) {
        result.add({eventDate: tasks});
      }
    });
    return result;
  }

  List<String> getEventsStringsForDate(
      Map<DateTime, List<dynamic>> events, DateTime targetDate) {
    List<String> result = [];
    print("abcd");

    events.forEach((eventDate, tasks) {
      print(eventDate.toString().substring(0, 10));
      if (eventDate.toString().substring(0, 10) ==
          targetDate.toString().substring(0, 10)) {
        String eventString =
            '${eventDate.toString().substring(0, 10)}: ${tasks.join(', ')}';
        result.add(eventString);
      }
    });

    return result;
  }
}
