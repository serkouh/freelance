import 'dart:convert';

import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/backend/handlers/reservations.dart';
import 'package:intl/intl.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:flutter/material.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DailyPage extends StatefulWidget {
  const DailyPage({super.key});

  @override
  _DailyPageState createState() => _DailyPageState();
}

class _DailyPageState extends State<DailyPage> {
  String selectedLanguage = 'frensh';
  List<Reservation> _futureReservations = [];
  List<Reservation> _futureReservationsFiltered = [];
  bool loading = true;
  DateTime? selectedDate;
  @override
  void initState() {
    super.initState();
    _loadLanguage();
    getReservations();
  }

  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'frensh';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  getReservations() async {
    _futureReservations = await getHistoriqueReservationByUserId();
    setState(() {
      _futureReservations
          .removeWhere((reservation) => reservation.status == "en attend");
      _futureReservationsFiltered = _futureReservations;
    });
  }

  FilterReservation(DateTime date) async {
    setState(() {
      _futureReservationsFiltered = _futureReservations
          .where((reservation) =>
              reservation.departDate.toString().substring(0, 10) ==
              date.toString().substring(0, 10))
          .toList();
    });
  }

  Future<List<Reservation>> getHistoriqueReservationByUserId() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    final String apiUrl = '$apiurl/getHistoriqueReservationByChauffeurId';
    final Map<String, dynamic> requestData = {'chauffeur_id': userId};

    final http.Response response = await http.post(
      Uri.parse(apiUrl),
      body: json.encode(requestData),
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
    );
    setState(() {
      loading = false;
    });
    print(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body)['Reservations'];
      print(jsonData);
      return jsonData.map((json) => Reservation.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        title: Text(translate('Historique des paiements')),
      ),
      backgroundColor: Colors.white,
      body: getBody(),
    );
  }

  Widget getBody() {
    var size = MediaQuery.of(context).size;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(color: Colors.white, boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.01),
                spreadRadius: 10,
                blurRadius: 3,
              ),
            ]),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        translate("Filtrer par jour"),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.transparent,
                            child: IconButton(
                              onPressed: () {
                                // Display previous week
                                setState(() {
                                  if (selectedDate != null) {
                                    selectedDate = selectedDate
                                        ?.subtract(const Duration(days: 7));
                                  } else {
                                    selectedDate = DateTime.now();
                                    selectedDate = selectedDate
                                        ?.subtract(const Duration(days: 7));
                                  }
                                });
                              },
                              icon: const Icon(Icons.arrow_back),
                              color: Colors.grey,
                            ),
                          ),
                          CircleAvatar(
                            backgroundColor: Colors.transparent,
                            child: IconButton(
                              onPressed: () {
                                // Display next week
                                setState(() {
                                  if (selectedDate != null) {
                                    selectedDate =
                                        selectedDate?.add(const Duration(days: 7));
                                  } else {
                                    selectedDate = DateTime.now();
                                    selectedDate =
                                        selectedDate?.add(const Duration(days: 7));
                                  }
                                });
                              },
                              icon: const Icon(Icons.arrow_forward),
                              color: Colors.grey,
                            ),
                          ),
                          CircleAvatar(
                            backgroundColor: Colors.transparent,
                            child: IconButton(
                              onPressed: () {
                                // Display all data without filter
                                setState(() {
                                  _futureReservationsFiltered =
                                      _futureReservations;

                                  selectedDate = null;
                                });
                              },
                              icon: const Icon(Icons.clear),
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.0, 0.5),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: generateDaysInWeek(),
                      )),
                  const SizedBox(
                      height:
                          20), // Added spacing between the days filter and the buttons
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: _futureReservationsFiltered.isNotEmpty
                  ? List.generate(_futureReservationsFiltered.length, (index) {
                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: (size.width - 40) * 0.7,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.grey.withOpacity(0.1),
                                      ),
                                      child: Center(
                                        child: Image.asset(
                                          choseImage(
                                              _futureReservationsFiltered[index]
                                                  .payement),
                                          width: 40,
                                          height: 40,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    SizedBox(
                                      width: (size.width - 90) * 0.5,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _futureReservationsFiltered[index]
                                                .departPlace,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            _futureReservationsFiltered[index]
                                                .departDate,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  Colors.black.withOpacity(0.5),
                                              fontWeight: FontWeight.w400,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: (size.width - 40) * 0.3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      "${_futureReservationsFiltered[index]
                                              .price
                                              .toStringAsFixed(2)} Dh",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                        color: AppColors.primaryGreenDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 65, top: 8),
                            child: Divider(
                              thickness: 0.8,
                            ),
                          ),
                        ],
                      );
                    })
                  : [
                      const SizedBox(
                        width: double.infinity,
                        height: 80,
                      ),
                      Image.asset(
                        'assets/images/icons/Screenshot 2024-04-05 122247-Photoroom.png-Photoroom.png',
                        width: 150,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        translate('Aucun paiement trouve'),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
            ),
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  String choseImage(String index) {
    if (index == '1') {
      return 'assets/images/icons/bank-c.png';
    } else if (index == '2') {
      return 'assets/images/logos/splash-logo.png';
    }
    return 'assets/images/icons/money.png';
  }

  List<Widget> generateDaysInWeek() {
    List<Widget> dayWidgets = [];
    List<Map<String, dynamic>> days = [];

    // Generate days for the selected week
    DateTime startOfWeek = (selectedDate ?? DateTime.now())
        .subtract(Duration(days: (selectedDate ?? DateTime.now()).weekday - 1));
    for (int i = 0; i < 7; i++) {
      DateTime currentDate = startOfWeek.add(Duration(days: i));
      days.add({
        'label': DateFormat('EEE').format(currentDate),
        'day': DateFormat('d').format(currentDate),
        'date': currentDate
      });
    }

    // Create widgets for each day
    for (int index = 0; index < days.length; index++) {
      dayWidgets.add(
        GestureDetector(
          onTap: () {
            setState(() {
              selectedDate = days[index]['date'];
              FilterReservation(days[index]['date']);
            });
          },
          child: SizedBox(
            width: (MediaQuery.of(context).size.width - 40) / 7,
            child: Column(
              children: [
                Text(
                  days[index]['label'],
                  style: const TextStyle(fontSize: 10),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selectedDate == days[index]['date']
                        ? AppColors.primaryGreenDark
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selectedDate == days[index]['date']
                          ? AppColors.primaryGreenDark
                          : Colors.black.withOpacity(0.1),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      days[index]['day'],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: selectedDate == days[index]['date']
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return dayWidgets;
  }
}
