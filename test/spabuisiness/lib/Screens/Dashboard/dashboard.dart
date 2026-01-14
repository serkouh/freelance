import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:spabuisiness/Screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/Screens/Dashboard/cards.dart';
import 'package:spabuisiness/Screens/Reservations/Edit_reservation.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import '../../translation/drawer_tr.dart';
import '../Logins/drawer.dart';

class dashboard extends StatefulWidget {
  @override
  _dashboardState createState() => _dashboardState();
}

class _dashboardState extends State<dashboard> {
  List<Reservation> placeses = [];
  List<bool> showAdditionalInfoList = [false, false, false];

  List<Reservation> placeses_filtred = [];
  bool loading = false;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Future<void> _fetchAndStoreBookingDetails() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();

      print(localId);
      final response = await http.post(
        Uri.parse('$apiurl/api/getBookingBySpaOwnerId'),
        body: {'id': localId},
        headers: <String, String>{
          'Authorization': authToken,
        },
      );
      print(localId);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['booking'] != null) {
          List<dynamic> salons = data['booking'];
          print(localId);
          List<Reservation> latestPlaces = salons.map((booking) {
            String dateString = booking['created_at'];
            DateTime dateTime = DateTime.parse(dateString);

// Format the DateTime object
            String formattedDate =
                DateFormat('dd MMMM y', 'fr_FR').format(dateTime);

            return Reservation(
              id: booking['id'].toString(),
              emailStaff: booking['user_offline']['email'].toString(),
              folder_number: booking['service']['name'].toString(),
              nameStaff: booking['staff']['name'].toString(),
              start_at: booking['start_at'].toString().substring(0, 16),
              phone_numberStaff: booking['user_offline']['name'].toString(),
              img: "$apiurl/storage/",
              adress: booking['at_address'].toString() == 'salon'
                  ? "Réservation au salon"
                  : "Réservation au client",
              name: booking['service']['salon']['name'].toString(),
              bookingStatus: booking['booking_status'].toString(),
              date: formattedDate,
              description: booking['description'].toString(),
              price: '0',
              reservationNumber:
                  booking['user_offline']['phone_number'].toString(),
              payment_status: booking['payment_status'].toString(),
            );
          }).toList();
          latestPlaces = latestPlaces.reversed.toList();
          setState(() {
            placeses_filtred = latestPlaces;
            placeses = latestPlaces;
            loading = false;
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
    setState(() {
      loading = false;
    });
  }

  String value1 = '0';
  String value2 = '0';
  String value3 = '0';
  String value4 = '0';
  Future<void> GetMainData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();

      print(localId);
      final response = await http.post(
        Uri.parse('$apiurl/api/dashboard'),
        body: {'id': localId},
        headers: <String, String>{
          'Authorization': authToken,
        },
      );
      print(localId);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        value1 = data['bookingCount'].toString();
        value2 = data['salonCount'].toString();
        value3 = data['clientCount'].toString();
        value4 = data['serviceCount'].toString();
      }
    } catch (error) {
      print('Error: $error');
    }
    setState(() {
      loading = false;
    });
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

  String translate(String key) {
    if (selectedLanguage == "English") {
      return AllEnglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      print("i m selected");
      return AllArabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    GetMainData();
    _fetchAndStoreBookingDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(translate("Tableau de bord")),
        actions: [NavBar()],
      ),
      drawer: CustomDrawer(
        currentPage: 7,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AnimatedCard(
                    imagePath:
                        'lib/assets/asdfghjk.png', // Replace with your image asset path
                    value: value1,
                    label: translate('Total des réservations'),
                  ),
                  AnimatedCard(
                    imagePath:
                        'lib/assets/Screenshot 2024-03-11 101457-Photoroom.png', // Replace with your image asset path
                    value: value2,
                    label: translate('Total des salons'),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AnimatedCard(
                    imagePath:
                        'lib/assets/6155818-Photoroom.png', // Replace with your image asset path
                    value: value3,
                    label: translate('Total des clients'),
                  ),
                  AnimatedCard(
                    imagePath:
                        'lib/assets/Screenshot 2024-03-11 102144-Photoroom.png', // Replace with your image asset path
                    value: value4,
                    label: translate("Total des services"),
                  ),
                ],
              ),
              SizedBox(
                height: 15,
              ),
              Text(
                translate("Liste réservations"),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: MainColor, // Change the color to match your theme
                ),
              ),
              SizedBox(
                height: 15,
              ),
              loading
                  ? Center(
                      child: JumpingDots(
                        color: MainColor,
                        radius: 10,
                        numberOfDots: 3,
                        animationDuration: Duration(milliseconds: 200),
                      ),
                    )
                  : placeses_filtred.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 48,
                                color: MainColor.withOpacity(0.8),
                              ),
                              SizedBox(height: 16),
                              Text(
                                translate(
                                  'Aucun réservations disponible',
                                ),
                                style: TextStyle(
                                  fontSize: 18,
                                  color: MainColor,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Expanded(
                          child: ListView.builder(
                            itemCount: placeses_filtred.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    // Toggle the open/close state for the tapped item
                                    showAdditionalInfoList[index] =
                                        !showAdditionalInfoList[index];
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.only(
                                      top: 16, left: 16, right: 16, bottom: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: MainColor,
                                      width: 1,
                                    ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      buildReservationItem(
                                          Icons.account_balance,
                                          translate('Salon'),
                                          placeses_filtred[index].name),
                                      buildReservationItem(
                                          Icons.room_service,
                                          translate('Nom de service'),
                                          placeses_filtred[index]
                                              .folder_number),
                                      buildReservationItem(
                                          Icons.person,
                                          translate('Personnel'),
                                          placeses_filtred[index].nameStaff),
                                      if (showAdditionalInfoList[
                                          index]) // Show additional info if open
                                        ...[
                                        buildReservationItem(
                                            Icons.people,
                                            translate('Nom client'),
                                            placeses_filtred[index]
                                                .phone_numberStaff),
                                        buildReservationItem(
                                            Icons.confirmation_number,
                                            translate('Numéro de téléphone'),
                                            placeses_filtred[index]
                                                .reservationNumber
                                                .toString()),
                                        buildReservationItem(
                                            Icons.assignment_turned_in,
                                            translate('Status'),
                                            placeses_filtred[index]
                                                .bookingStatus),
                                        buildReservationItem(
                                            Icons.location_on,
                                            translate('Adresse de réservation'),
                                            placeses_filtred[index].adress),
                                        buildReservationItem(
                                            Icons.calendar_today,
                                            translate('Date de réservation'),
                                            placeses_filtred[index].date),
                                      ],
                                      Row(
                                        children: [
                                          Spacer(),
                                          showAdditionalInfoList[index]
                                              ? Container(
                                                  height: 30,
                                                  child: ElevatedButton.icon(
                                                    onPressed: () {
                                                      /*Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => edit_salon_availability()),
            );*/
                                                      showChangeStatusDialog(
                                                          context,
                                                          placeses_filtred[
                                                                  index]
                                                              .id,
                                                          placeses_filtred[
                                                                  index]
                                                              .bookingStatus,
                                                          (value) {
                                                        setState(() {
                                                          showAdditionalInfoList[
                                                                  index] =
                                                              !showAdditionalInfoList[
                                                                  index];
                                                        });
                                                      });
                                                    },
                                                    icon: Icon(Icons.edit,
                                                        size: 15),
                                                    label: Text(
                                                      translate('Modifier'),
                                                      style: TextStyle(
                                                          fontSize: 14),
                                                    ),
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      primary: MainColor,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                10), // Adjust the border radius
                                                      ),
                                                    ),
                                                  ))
                                              : Container(
                                                  height: 30,
                                                  child: ElevatedButton.icon(
                                                    onPressed: () {
                                                      setState(() {
                                                        // Toggle the open/close state for the tapped item
                                                        showAdditionalInfoList[
                                                                index] =
                                                            !showAdditionalInfoList[
                                                                index];
                                                      });
                                                    },
                                                    icon: Icon(Icons.visibility,
                                                        size: 15),
                                                    label: Text(
                                                      translate('Details'),
                                                      style: TextStyle(
                                                          fontSize: 14),
                                                    ),
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      primary: Color.fromARGB(
                                                          255, 41, 113, 43),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                10), // Adjust the border radius
                                                      ),
                                                    ),
                                                  ))
                                        ],
                                      )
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
    );
  }

  Widget buildEditButton() {
    return Container(
        height: 30,
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => EditReservation()),
            );
          },
          icon: Icon(Icons.edit, size: 15),
          label: Text(
            translate('Modifier'),
            style: TextStyle(fontSize: 14),
          ),
          style: ElevatedButton.styleFrom(
            primary: MainColor,
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(10), // Adjust the border radius
            ),
          ),
        ));
  }

  String extractPlainText(String htmlContent) {
    var document = parse(htmlContent);
    return parse(document.body!.text).documentElement!.text;
  }

  Widget buildReservationItem(IconData icon, String label, String text) {
    // Common styling properties
    TextStyle labelStyle = TextStyle(
      fontWeight: FontWeight.bold,
      color: Colors.black87,
      fontSize: 13,
    );
    TextStyle textStyle = TextStyle(
      fontWeight: FontWeight.normal,
      color: Colors.black87,
      fontSize: 13,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 15,
            color: MainColor,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label + ": ",
                  style: labelStyle,
                ),
                Text(
                  text,
                  style: textStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget dropdownWidget(BuildContext context, String dropdownValue,
      void Function(String?)? onChanged) {
    return Container(
      height: 45,
      width: MediaQuery.of(context).size.width * 0.42,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          hint: Text(translate(" Status")),
          value: dropdownValue,
          onChanged: onChanged,
          style: TextStyle(
            color: Colors.white, // Text color
            fontSize: 14.0, // Text size
          ),
          icon: Icon(
            Icons.arrow_drop_down, // Change icon to dropdown arrow
            color: Colors.black,
          ),
          iconSize: 20,
          isDense: true,
          elevation: 8,
          dropdownColor: Colors.grey[100],
          borderRadius: BorderRadius.circular(15),
          items: <String>['reçu', 'accepté', 'traité', 'annuler']
              .map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Container(
                padding: EdgeInsets.symmetric(
                    vertical: 8.0, horizontal: 16.0), // Adjust padding
                child: Text(
                  value,
                  style: TextStyle(
                    color: Colors.black, // Dropdown item text color
                    fontSize: 14.0, // Dropdown item text size
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void showChangeStatusDialog(BuildContext context, String id,
      String initialStatus, void Function(String) onChanged) {
    String newStatus = initialStatus; // Initialize newStatus with initialStatus

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  buildTitle(translate('Status')),
                  SizedBox(height: 15),
                  dropdownWidget(context, newStatus, (value) {
                    setState(() {
                      if (value != null) {
                        newStatus = value;
                      }
                    });
                  }),
                ],
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(
                    initialStatus); // Return initialStatus when Cancel is pressed
              },
              child: Text(translate('Annuler')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                primary: MainColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop(newStatus);
                ChangeStatus(newStatus, id);
              },
              child: Text(translate('Enregistrer')),
            ),
          ],
        );
      },
    );
  }

  static Widget buildTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: MainColor, // Change the color to match your theme
      ),
    );
  }

  Future<void> ChangeStatus(String status, String id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    Map<String, String> headers = {
      'Authorization': authToken,
    };
    print(id);
    try {
      final response = await http.post(
        Uri.parse('$apiurl/api/changeBookingstatus'),
        headers: headers,
        body: {"status": status, "booking_id": id},
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Status bien changer'),
          onDismiss: () {},
        ).show(context);

        print("POST request successful");
        print("Response: ${json.decode(response.body)['message']}");
        _fetchAndStoreBookingDetails();
      } else {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(response.body),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        print("Response: ${response.body}");
      }
    } catch (error) {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(error.toString()),
        onDismiss: () {},
      ).show(context);
      print('Error: $error');
    }
  }
}

class Reservation {
  String id;
  String folder_number;
  String start_at;
  String nameStaff;
  String phone_numberStaff;
  String emailStaff;
  String name;

  String date;
  String description;
  String price;
  String reservationNumber;
  String bookingStatus;
  String payment_status;
  String img;
  String adress;

  Reservation({
    required this.id,
    required this.folder_number,
    required this.start_at,
    required this.nameStaff,
    required this.phone_numberStaff,
    required this.name,
    required this.emailStaff,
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
