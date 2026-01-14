import 'dart:convert';

import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/backend/handlers/reservations.dart';
import 'package:mojanah/payments/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class DailyPage extends StatefulWidget {
  const DailyPage({super.key});

  @override
  _DailyPageState createState() => _DailyPageState();
}

class _DailyPageState extends State<DailyPage> {
  int activeDay = 3;
  String selectedLanguage = 'french';
  List<Reservation> _futureReservations = [];
  bool loading = true;

  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    getreservations();
  }

  getreservations() async {
    _futureReservations = await getHistoriqueReservationByUserId();
    setState(() {
      _futureReservations
          .removeWhere((reservation) => reservation.status == "en attend");
      //  _futureReservations = _futureReservations.reversed.toList();
    });
  }

  Future<List<Reservation>> getHistoriqueReservationByUserId() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    final String apiUrl = '$apiurl/getHistoriqueReservationByUserId';
    final Map<String, dynamic> requestData = {'user_id': userId};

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
    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body)['Reservations'];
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
          const SizedBox(
            height: 30,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: Column(
              children: _futureReservations.isNotEmpty
                  ? List.generate(_futureReservations.length, (index) {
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
                                        color: grey.withOpacity(0.1),
                                      ),
                                      child: Center(
                                        child: Image.asset(
                                          choseimage(_futureReservations[index]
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
                                            _futureReservations[index]
                                                .departPlace,
                                            style: const TextStyle(
                                                fontSize: 15,
                                                color: black,
                                                fontWeight: FontWeight.w500),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            _futureReservations[index]
                                                .departDate,
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: black.withOpacity(0.5),
                                                fontWeight: FontWeight.w400),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: (size.width - 40) * 0.3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      "${(_futureReservations[index].SubPrice ==
                                                      '0'
                                                  ? _futureReservations[index]
                                                      .price
                                                  : double.parse(
                                                      _futureReservations[index]
                                                          .SubPrice))
                                              .toStringAsFixed(2)} Dh",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                          color: AppColors.primaryGreenDark),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 65, top: 8),
                            child: Divider(
                              thickness: 0.8,
                            ),
                          )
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
          const SizedBox(
            height: 15,
          ),
        ],
      ),
    );
  }

  choseimage(String index) {
    if (index == '1') {
      return 'assets/images/icons/bank-c.png';
    } else if (index == '2') {
      return 'assets/images/logos/splash-logo.png';
    }
    return 'assets/images/icons/money.png';
  }
}
