import 'dart:convert';

import 'package:aircub/screens/chat_details.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/screens/profile_prestataire.dart';
import 'package:aircub/view/global-widgets/double_click_exit.dart';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;

import '../models/arcive/LogIn.dart';
import '../transition/drawer_tr.dart';

class Reservations extends StatefulWidget {
  @override
  _ReservationsState createState() => _ReservationsState();
}

class _ReservationsState extends State<Reservations> {
  TextEditingController commentController = TextEditingController();
  double rating = 0;

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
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

  List<Reservation> placeses = [];
  List<Reservation> placeses_filtred = [];
  bool loading = true;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Future<void> _fetchAndStoreBookingDetails() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = prefs.getString('authToken').toString();
      final response = await http.get(
        Uri.parse('https://app.aircub.ma/api/reservation'),
        headers: {
          'Authorization':
              'Bearer $authToken', // Include the token in the headers
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['reservations'] != null) {
          List<dynamic> reservations = data['reservations'];

          List<Reservation> latestReservations =
              reservations.map((reservation) {
            print('Reservation ID: ${reservation['id']}');
            print('Reference: ${reservation['reference']}');
            print('Prestation ID: ${reservation['prestation_id']}');
            print('Client ID: ${reservation['client_id']}');
            print('Status: ${reservation['status']}');
            print('Date: ${reservation['date']}');
            print('Brut: ${reservation['brut']}');
            print('Comission: ${reservation['comission']}');
            print('Number: ${reservation['nbr']}');
            print('Price: ${reservation['price']}');
            print('Payment Method: ${reservation['payment_method']}');
            print('Address: ${reservation['adresse']}');
            print('-----------------------------------------');
            List<dynamic> mediaList =
                reservation['prestataire']['media'] as List<dynamic>;
            print(mediaList);
            List<String> imageUrls = [];

            for (var media in mediaList) {
              if (media.containsKey('original_url')) {
                if (media['collection_name'] == 'gallery' &&
                    !media['original_url'].toString().contains("pdf")) {
                  imageUrls.add(media['original_url']);
                }
              }
            }

            print(imageUrls);

            String avatarUrl = imageUrls.isNotEmpty
                ? imageUrls[0]
                : "https://cdn.vectorstock.com/i/preview-1x/17/61/male-avatar-profile-picture-vector-10211761.jpg";
            print(reservation['prestataire']['id'].toString());
            return Reservation(
              info1: '',
              info2: '',
              info3: '',
              info4: '',
              info5: '',
              pres_desc: reservation['prestataire']['description'].toString(),
              city: reservation['prestataire']['city'].toString(),
              title: reservation['prestation']['title'] ?? '',
              prees_id: reservation['prestataire']['id'].toString(),
              img: avatarUrl,
              adress: reservation['adresse'].toString(),
              name: reservation['prestataire']['firstname'].toString() +
                  ' ' +
                  reservation['prestataire']['lastname'].toString(),
              bookingStatus: reservation['status'].toString(),
              date: reservation['date'].toString().substring(0, 10) +
                  " - " +
                  reservation['hour'].toString().substring(0, 5),
              description: reservation['prestation']['description'].toString(),
              price: reservation['price'].toString(),
              reservationNumber: reservation['id'],
              payment_status: reservation['payment_status'].toString(),
            );
          }).toList();

          latestReservations = latestReservations.reversed.toList();

          setState(() {
            placeses_filtred = latestReservations;
            placeses = latestReservations;
            loading = false;
          });

          print('Latest 8 reservations: ${placeses_filtred.length}');
        } else {
          print('Error 1: ${response.statusCode}');
        }
      }
    } catch (error) {
      print('Error 2: $error');
    }

    setState(() {
      loading = false;
    });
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
    return DoubleClickExit(
      message:
          translate('Appuyez à nouveau pour quitter', AllArabic, AllEnglish),
      screen: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Adjust the spacing as needed
                Text(
                  translate('Mes reservations', AllArabic, AllEnglish),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005187),
                  ),
                ),
              ],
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
              icon: const Icon(Icons.menu, color: Colors.transparent),
              onPressed: () {
                // _scaffoldKey.currentState?.openDrawer();
              },
            ),
          ],
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        drawer: CustomDrawer(currentPage: 10),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //const SizedBox(height: 16),
                Expanded(
                  child: loading
                      ? JumpingDots(
                          color: Color(0xFF005187),
                          radius: 10,
                          numberOfDots: 3,
                          animationDuration: Duration(milliseconds: 200),
                        )
                      : placeses_filtred.isEmpty
                          ? Center(
                              child: Container(
                                margin: EdgeInsets.all(20),
                                padding: EdgeInsets.all(20),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 48,
                                      color: Color(0xFF005187).withOpacity(0.8),
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      translate('Aucun réservations disponible',
                                          AllArabic, AllEnglish),
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Color(0xFF005187),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: placeses_filtred.length,
                              itemBuilder: (context, index) {
                                return Card(
                                  elevation:
                                      4, // Add elevation for a modern look
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        ProfilePrestataire(
                                                      userId: placeses_filtred[
                                                              index]
                                                          .prees_id
                                                          .toString(),
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: CircleAvatar(
                                                backgroundImage: NetworkImage(
                                                  placeses_filtred[index]
                                                      .img
                                                      .toString(),
                                                ),
                                                radius: 20,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    placeses_filtred[index]
                                                        .name
                                                        .toString(),
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF005187),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    placeses_filtred[index]
                                                                .pres_desc !=
                                                            'null'
                                                        ? placeses_filtred[
                                                                index]
                                                            .pres_desc
                                                        : '',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Chip(
                                              backgroundColor:
                                                  const Color(0xFF005187)
                                                      .withOpacity(0.8),
                                              label: Text(
                                                placeses_filtred[index]
                                                    .bookingStatus
                                                    .toString(),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 12),
                                        Divider(
                                          color: Color(0xFF005187),
                                          thickness: 1,
                                          height: 10,
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          placeses_filtred[index]
                                              .title
                                              .toString(),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF005187),
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          placeses_filtred[index].description !=
                                                  'null'
                                              ? placeses_filtred[index]
                                                  .description
                                              : '',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        SizedBox(height: 12),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.calendar_today,
                                                  size: 18,
                                                  color: Color(0xFF005187),
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  "${placeses_filtred[index].date}",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                SizedBox(width: 20),
                                              ],
                                            ),
                                            SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.location_on,
                                                  size: 18,
                                                  color: Color(0xFF005187),
                                                ),
                                                SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    "${placeses_filtred[index].adress.toString()}",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.black,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 12),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Column(
                                                  children: [
                                                    ElevatedButton(
                                                      onPressed: () async {
                                                        await send_message(
                                                            index);
                                                      },
                                                      /*  icon: Icon(
                                                        Icons.chat_bubble,
                                                        color: Colors.white,
                                                        size: 20,
                                                      ),*/
                                                      child: Text(
                                                        translate(
                                                            "Envoyer un message",
                                                            AllArabic,
                                                            AllEnglish),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            Color(0xFF005187),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                      ),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () {
                                                        showReviewDialog(
                                                            placeses_filtred[
                                                                    index]
                                                                .prees_id);
                                                      },
                                                      child: Text(
                                                        translate(
                                                            'Laissez un commentaire',
                                                            AllArabic,
                                                            AllEnglish),
                                                        style: TextStyle(
                                                            color: Color(
                                                                0xFF005187)),
                                                      ),
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            Colors.grey[300],
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        elevation: 5.0,
                                                        shadowColor: Color(
                                                                0xFF005187)
                                                            .withOpacity(0.5),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Text(
                                                      "${placeses_filtred[index].price.toString()} Dh",
                                                      style: const TextStyle(
                                                        fontSize: 18,
                                                        color:
                                                            Color(0xFF005187),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                  ],
                                                )
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> showReviewDialog(String id) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          content: Container(
            //height: 2,
            width: 300,
            padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(translate("Donnez-nous votre avis", AllArabic, AllEnglish),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF005187),
                    )),
                SizedBox(height: 24),
                Row(
                  children: [
                    Text(translate("Note", AllArabic, AllEnglish) + " :",
                        style: TextStyle(
                          fontSize: 16,
                          // fontWeight: FontWeight.bold,
                          color: Color(0xFF005187),
                        )),
                    RatingBar.builder(
                      initialRating: rating,
                      minRating: 1,
                      direction: Axis.horizontal,
                      allowHalfRating: false,
                      itemCount: 5,
                      itemSize: 25,
                      itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                      itemBuilder: (context, _) => Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),
                      onRatingUpdate: (newRating) {
                        setState(() {
                          rating = newRating;
                        });
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16),
                /*  Text(
                  "Ajoutez un commentaire",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005187),
                  ),
                ),
                SizedBox(height: 8),*/
                TextField(
                  controller: commentController,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: translate(
                        'Ajoutez un commentaire...', AllArabic, AllEnglish),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF005187)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Align(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          translate("Annuler", AllArabic, AllEnglish),
                          style: TextStyle(color: Color(0xFF005187)),
                        ),
                      ),
                      SizedBox(width: 10), // Add spacing between buttons
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await postAvis(rating, commentController.text, id);
                          // await getReviews();
                          setState(() {
                            commentController.text = '';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF005187),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          translate("Soumettre", AllArabic, AllEnglish),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> postAvis(double rate, String comment, String id) async {
    String apiUrl = "https://app.aircub.ma/api/avis";
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': authToken,
    };
    print(rate.toStringAsFixed(0));
    print(authToken);
    print(comment);
    print(id);
    Map<String, dynamic> body = {
      "rate": rate.toStringAsFixed(0),
      "comment": comment,
      "prestataire_id": id,
    };
    body.forEach((key, value) {
      print('$key: $value');
    });
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Commentaire bien envoyé'),
          onDismiss: () {},
        ).show(context);

        print("POST request successful");
        print("Response: ${response.body}");
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(
              "Vous avez déjà envoyé un message à ce prestataire auparavant"),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (e) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(e.toString()),
        onDismiss: () {},
      ).show(context);
      print("Error during POST request: $e");
    }
  }

  send_message(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? localId = prefs.getString('id');
    if (localId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatPage(
            id: placeses_filtred[index].prees_id.toString(),
            sender: placeses_filtred[index].name.toString(),
          ),
        ),
      );
    } else {
      notLoggedIn(context, selectedLanguage);
    }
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
  String prees_id;
  String city;
  String title;
  String pres_desc;
  String info1;
  String info2;
  String info3;
  String info4;
  String info5;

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
    required this.prees_id,
    required this.city,
    required this.title,
    required this.pres_desc,
    required this.info1,
    required this.info2,
    required this.info3,
    required this.info4,
    required this.info5,
  });
}
