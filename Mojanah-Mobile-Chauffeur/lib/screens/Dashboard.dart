import 'dart:convert';

import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:flutter/material.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String selectedLanguage = 'french';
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

  String totalPrice = '0';
  String reservationNumber = '0';
  String vehiculeNumber = '0';
  String fraisMojanah = '0';
  String totalCommission = '0';
  String sold = '0';

  Future<List<_PaymentData>> GetDashbaord() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    final Map<String, dynamic> body = {
      "user_id": int.parse(userId ?? '0'),
    };

    try {
      final http.Response response = await http.post(
        Uri.parse("$apiurl/statistique"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<_PaymentData> chartData = [];

        Map<String, dynamic> json = jsonDecode(response.body);
        chartData.add(_PaymentData(
            'Cash',
            json['mojannahPay']?['price_by_payment_methode'] ?? 0,
            const Color.fromARGB(255, 19, 102, 169)));
        chartData.add(_PaymentData(
            'carte bancaire',
            json['carteBancaire']?['price_by_payment_methode'] ?? 0,
            Colors.green));
        chartData.add(_PaymentData(
            'Espece',
            json['especes']?['price_by_payment_methode'] ?? 0,
            const Color.fromARGB(255, 234, 213, 22)));
        return chartData;
      } else {
        print(response.body);
        return [];
      }
    } catch (error) {
      print('Failed to make the API call: $error');
      return [];
    }
  }

  List<_PaymentData> dara = [
    _PaymentData('Mojanah pay', 0, const Color.fromARGB(255, 19, 102, 169)),
    _PaymentData('Carte bancaire', 0, Colors.green),
    _PaymentData('Espèce', 0, const Color.fromARGB(255, 234, 213, 22)),
  ];

  Future<void> GetDashbaordInistate() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    final Map<String, dynamic> body = {
      "user_id": int.parse(userId ?? '0'),
    };

    try {
      final http.Response response = await http.post(
        Uri.parse("$apiurl/statistique"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );
      print("////////////////////////////////////////////mmmm");
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<_PaymentData> chartData = [];

        Map<String, dynamic> json = jsonDecode(response.body);
        chartData.add(_PaymentData(
            'Mojanah pay',
            json['mojannahPay']?['price_by_payment_methode'] ?? 0,
            const Color.fromARGB(255, 19, 102, 169)));
        chartData.add(_PaymentData(
            'Carte bancaire',
            json['carteBancaire']?['price_by_payment_methode'] ?? 0,
            Colors.green));
        chartData.add(_PaymentData(
            'Espèce',
            json['especes']?['price_by_payment_methode'] ?? 0,
            const Color.fromARGB(255, 234, 213, 22)));

        totalPrice = _parseToDouble(json['totalPrice']?['total_price'])
            .toStringAsFixed(1);
        reservationNumber =
            _parseToDouble(json['reservationNumber']).toStringAsFixed(0);
        vehiculeNumber =
            _parseToDouble(json['vehiculeNumber']).toStringAsFixed(0);
        fraisMojanah = _parseToDouble(json['fraisMojanah']?['frais_mojanah'])
            .toStringAsFixed(1);
        totalCommission =
            _parseToDouble(json['totalCommission']?['frais_mojanah'])
                .toStringAsFixed(1);

        dara = chartData;
        setState(() {});
      } else {
        print(response.body);
      }
    } catch (error) {
      print('Failed to make the API call: $error');
    }
  }

  double _parseToDouble(dynamic value) {
    if (value == null) {
      return 0.0;
    } else if (value is int) {
      return value.toDouble();
    } else if (value is double) {
      return value;
    } else {
      throw Exception('Unexpected value type: ${value.runtimeType}');
    }
  }

  Future<void> fetchSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      sold = prefs.getString('solde2') ?? '0';
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    GetDashbaordInistate();
    fetchSavedUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Light grey background color
      appBar: AppBar(
        title: Text(
          translate('Statistique des revenue'),
          style: const TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.0, // Remove the shadow
      ),
      body: Container(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(children: [
                  FutureBuilder<List<_PaymentData>>(
                    future: GetDashbaord(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (!snapshot.hasData || snapshot.data == null) {
                        return const Center(child: Text('No data available'));
                      } else {
                        return SfCircularChart(
                          series: <CircularSeries>[
                            DoughnutSeries<_PaymentData, String>(
                              dataSource: snapshot.data,
                              xValueMapper: (_PaymentData data, _) =>
                                  data.paymentType,
                              yValueMapper: (_PaymentData data, _) =>
                                  data.percentage,
                              pointColorMapper: (_PaymentData data, _) =>
                                  data.color,
                              dataLabelSettings:
                                  const DataLabelSettings(isVisible: false),
                              innerRadius:
                                  '70%', // Make the donut chart thinner
                            ),
                          ],
                        );
                      }
                    },
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${totalPrice.toString()} Dh',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8), // Space between the two texts
                          Text(
                            translate("Chiffre d'affaires"),
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 0), // Space between the chart and the row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: dara.map((data) {
                    return Row(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: data.color,
                              ),
                            ),
                            const SizedBox(
                                width: 4), // Space between the dot and text
                            Text(data.paymentType),
                          ],
                        ),
                        if (data != dara.last)
                          const Padding(
                            padding:
                                EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text('|'),
                          ),
                      ],
                    );
                  }).toList(),
                ),
                const SizedBox(
                    height: 20), // Space between the chart and the next section
                Text(
                  translate('Solde'),
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
                const SizedBox(height: 12), // Space between the title and the card
                Container(
                  height: 70,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white, // Card color set to white
                    borderRadius: BorderRadius.circular(8), // Rounded corners
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5), // Shadow color
                        spreadRadius: 1, // Spread radius
                        blurRadius: 3, // Blur radius
                        offset: const Offset(0, 3), // Offset of the shadow
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12), // Padding for the card content
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.receipt_long,
                            size: 24,
                            color: AppColors.primaryGreenDark,
                          ),
                          const SizedBox(width: 8), // Space between icon and text
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$sold Dh',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(
                                  height: 4), // Space between icon and text

                              Text(
                                translate("Voir l'historique de vos paiements"),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(), // Maximum space between elements
                      const Icon(
                        Icons.arrow_forward,
                        size: 24,
                        color: Colors.black,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24), // Space between the title and the card
                Text(
                  translate('Statistics'),
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: PaymentCard(
                        amount: '$totalPrice Dh',
                        description: translate("Chiffre d'affaires"),
                        icon: Icons.attach_money,
                        iconColor: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 16), // Space between cards
                    Expanded(
                      child: PaymentCard(
                        amount:
                            '${(double.parse(totalPrice) - double.parse(totalCommission)).toStringAsFixed(1)} Dh',
                        description: translate("Chiffre d'affaires brut"),
                        icon: Icons.account_balance_wallet,
                        iconColor: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PaymentCard(
                        amount: '$totalCommission Dh',
                        description: translate("Total commission"),
                        icon: Icons.money_off,
                        iconColor: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 16), // Space between cards
                    Expanded(
                      child: PaymentCard(
                        amount: '${dara[2].percentage} Dh',
                        description: translate("Espèce"),
                        icon: Icons.money,
                        iconColor: Colors.brown,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PaymentCard(
                        amount: '${dara[1].percentage} Dh',
                        description: translate("Carte bancaire"),
                        icon: Icons.credit_card,
                        iconColor: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 16), // Space between cards
                    Expanded(
                      child: PaymentCard(
                        amount: vehiculeNumber,
                        description: translate("Total véhicule"),
                        icon: Icons.directions_car,
                        iconColor: Colors.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16), // Space between rows
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.45,
                  height: 63,
                  child: PaymentCard(
                    amount: reservationNumber,
                    description: translate("Total réservations"),
                    icon: Icons.event_note,
                    iconColor: Colors.orange,
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          )),
    );
  }
}

class _PaymentData {
  _PaymentData(this.paymentType, this.percentage, this.color);

  final String paymentType;
  final double percentage;
  final Color color;
}

class PaymentCard extends StatelessWidget {
  final String amount;
  final String description;
  final IconData icon;
  final Color iconColor;

  const PaymentCard({
    Key? key,
    required this.amount,
    required this.description,
    required this.icon,
    required this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white, // Card color set to white
        borderRadius: BorderRadius.circular(8), // Rounded corners
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5), // Shadow color
            spreadRadius: 1, // Spread radius
            blurRadius: 3, // Blur radius
            offset: const Offset(0, 3), // Offset of the shadow
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 12), // Padding for the card content
      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
            color: iconColor,
          ),
          const SizedBox(width: 8), // Space between icon and text
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4), // Space between amount and description
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
/*
Chiffre d'affaires = Total price
Chiffre d'affaires brut = Total price - Total commission (frais mojanah)
Total commission = Total commission
Espèce
Carte bancaire
Total véhicule
Total réservations

*/
