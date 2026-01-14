import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_app/Models/Drawer.dart';
import 'package:spa_app/page_transltion/drawer_tr.dart';
import 'package:spa_app/page_transltion/home_tr.dart';
import 'package:spa_app/screens/search_map.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;

class Booked extends StatefulWidget {
  @override
  _BookedState createState() => _BookedState();
}

class _BookedState extends State<Booked> {
  List<Reservation> placeses = [];
  List<Reservation> placeses_filtred = [];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Future<void> _fetchAndStoreBookingDetails() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();

      final response = await http.post(
        Uri.parse('https://app.spabooking.pro/api/getBookingByClient'),
        body: {'client_id': localId},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['booking'] != null) {
          List<dynamic> salons = data['booking'];

          List<Reservation> latestPlaces = salons.map((salon) {
            // Print the data before creating Reservation object
            print('Salon ID: ${salon['id']}');
            print('Salon Name: ${salon['service']['salon']['name']}');
            print('User Name: ${salon['user']['name']}');
            print('Booking Status: ${salon['booking_status']}');
            print('Date: ${salon['created_at']}');
            print('Description: ${salon['service']['description']}');
            print('Price: ${salon['price']}');
            print('Reservation Number: ${salon['id']}');
            print('Payment Status: ${salon['payment_status']}');
            print('-----------------------------------------');
            return Reservation(
              img: "https://app.spabooking.pro/storage/" +
                  salon['service']['salon']['logo'],
              adress: salon['service']['salon']['address'],
              name: salon['user']['name'],
              bookingStatus: salon['booking_status'],
              date: salon['created_at'],
              description: salon['service']['description'],
              price: salon['service']['price'],
              reservationNumber: salon['id'],
              payment_status: salon['payment_status'],
            );
          }).toList();
          latestPlaces = latestPlaces.reversed.toList();
          setState(() {
            placeses_filtred = latestPlaces;
            placeses = latestPlaces;
          });

          // Optionally, you can print or use the latest bookings
          print('Latest 8 bookings: ${placeses_filtred.length}');
        } else {
          print('Error: ${response.statusCode}');
        }
      }
    } catch (error) {
      print('Error: $error');
    }
  }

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

  String translate(String key, Map<String, String> translationMap) {
    return translationMap[key] ?? key;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();

    _fetchAndStoreBookingDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: const Color(0xFFD91B5B),
        elevation: 0,
        title: Center(
          child: Image.asset(
            "Assets/1-removebg-preview.png",
            height: 30,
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
            icon: const Icon(Icons.map, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MyMap()),
              );
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawer(
          currentPage: selectedLanguage == "English"
              ? translate('Réservation', drawer_English)
              : selectedLanguage == "Arabic"
                  ? translate('Réservation', drawer_Arabic)
                  : 'Réservation'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selectedLanguage == "English"
                    ? translate('Réservations', home_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Réservations', home_Arabic)
                        : 'Réservations',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD91B5B)),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: placeses_filtred
                      .length, // Replace with your actual data length
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFFD91B5B), width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(children: [
                                Text((selectedLanguage == "English"
                                        ? translate(
                                            'Réservations', home_English)
                                        : selectedLanguage == "Arabic"
                                            ? translate(
                                                'Réservations', home_Arabic)
                                            : 'Réservations') +
                                    " "),
                                Text(
                                  placeses_filtred[index]
                                      .reservationNumber
                                      .toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ]),
                              const SizedBox(width: 8),
                              Row(children: [
                                Chip(
                                  label: Text(
                                    placeses_filtred[index]
                                        .bookingStatus
                                        .toString(),
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  backgroundColor: placeses_filtred[index]
                                              .bookingStatus ==
                                          'accepté'
                                      ? Colors.orange
                                      : placeses_filtred[index].bookingStatus ==
                                              'traité'
                                          ? Colors.green
                                          : placeses_filtred[index]
                                                      .bookingStatus ==
                                                  'reçu'
                                              ? Colors.yellow
                                              : Colors.lightBlue.shade200,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 0),
                                ),
                                const SizedBox(width: 5),
                                /*  Chip(
                                  label: Text(
                                    placeses_filtred[index]
                                        .payment_status
                                        .toString(),
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  backgroundColor: Colors.amber.shade200,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                ),*/
                              ])
                            ],
                          ),
                          const Divider(
                            color: Color(0xFFD91B5B),
                            thickness: 2,
                          ),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedNetworkImage(
                                  imageUrl:
                                      placeses_filtred[index].img.toString(),
                                  placeholder: (context, url) =>
                                      const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                  height: 60,
                                  width: 60,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                              Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.5,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        placeses_filtred[index].name.toString(),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFD91B5B),
                                        ),
                                        overflow: TextOverflow
                                            .ellipsis, // Truncate with ellipsis
                                        maxLines:
                                            1, // Set the maximum number of lines
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        extractPlainText(placeses_filtred[index]
                                            .description
                                            .toString()),
                                        style: const TextStyle(fontSize: 14),
                                        overflow: TextOverflow
                                            .ellipsis, // Truncate with ellipsis
                                        maxLines:
                                            1, // Set the maximum number of lines
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.3,
                                          child: Text(
                                            placeses_filtred[index]
                                                .adress
                                                .toString(),
                                            style:
                                                const TextStyle(fontSize: 12),
                                            overflow: TextOverflow
                                                .ellipsis, // Truncate with ellipsis
                                            maxLines:
                                                1, // Set the maximum number of lines
                                          )),
                                    ],
                                  )),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(children: [
                                  Text(
                                    "Créé le : " +
                                        DateTime.parse(placeses_filtred[index]
                                                .date
                                                .toString())
                                            .toLocal()
                                            .toString()
                                            .substring(0, 16)
                                            .replaceAll('T', ' - '),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ]),
                                Row(children: [
                                  Text(selectedLanguage == "English"
                                      ? translate('Prix total: ', home_English)
                                      : selectedLanguage == "Arabic"
                                          ? translate(
                                              'Prix total: ', home_Arabic)
                                          : 'Prix total: '),
                                  Text(
                                    placeses_filtred[index].price.toString() +
                                        " Dh",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFD91B5B),
                                    ),
                                  ),
                                ]),
                              ]),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String extractPlainText(String htmlContent) {
    var document = parse(htmlContent);
    return parse(document.body!.text).documentElement!.text;
  }
}

class Reservation {
  String name;
  String date;
  String description;
  String price;
  int reservationNumber;
  String bookingStatus;
  String payment_status;
  String img;
  String adress;

  Reservation({
    required this.name,
    required this.date,
    required this.description,
    required this.price,
    required this.reservationNumber,
    required this.bookingStatus,
    required this.payment_status,
    required this.img,
    required this.adress,
  });
}
