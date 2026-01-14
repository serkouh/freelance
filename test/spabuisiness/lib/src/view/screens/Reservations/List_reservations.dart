import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:spabuisiness/Screens/Peaple/create_staff.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/models/reservation.dart';
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:spabuisiness/src/state/providers/reservations_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Reservations/Edit_reservation.dart';
import 'package:spabuisiness/src/view/screens/Reservations/createReservation.dart';
import 'package:spabuisiness/src/view/screens/Reservations/local_widgets/reservation_info_card.dart';

import '../../../../../translation/drawer_tr.dart';
import '../Logins/drawer.dart';

class Booked extends StatefulWidget {
  @override
  _BookedState createState() => _BookedState();
}

class _BookedState extends State<Booked> {
  // List<bool> showAdditionalInfoList = [false, false, false];

  // List<Reservation> placeses = [];
  // List<Reservation> placeses_filtred = [];
  // bool loading = true;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  // Future<void> _fetchAndStoreBookingDetails() async {
  //   try {
  //     SharedPreferences prefs = await SharedPreferences.getInstance();
  //     String? localId = prefs.getString('id').toString();
  //     String userRole = prefs.getString('userRole')?.toString() ?? '';
  //     // String? authToken = "Bearer " + prefs.getString('authToken').toString();
  //     http.Response? theResponse;
  //     List<http.Response> responses = [];
  //     Map? staffService;
  //     List staffServices = [];
  //     Map? staffSalon;
  //     if (userRole.toLowerCase() == 'spa owner') {
  //       theResponse = await SPAHttpClient().post('/getBookingBySpaOwnerId', includeUserIdInBody: true);
  //     } else if (userRole.toLowerCase() == 'staff') {
  //       final http.Response serviceByUserIdResponse = await SPAHttpClient().post(
  //         '/getServiceAndStaffAndSalonByUserId',
  //         body: {
  //           'user_id': localId,
  //           'role': userRole.toLowerCase(),
  //         },
  //       );

  //       if (serviceByUserIdResponse.statusCode == 200) {
  //         bool isNullOrEmpty(val) => val == null || val.isEmpty;
  //         final Map<String, dynamic> rawData = json.decode(serviceByUserIdResponse.body);

  //         if (rawData['status'] && !isNullOrEmpty(rawData['salon_staff']) && !isNullOrEmpty(rawData['salon_staff'][0]['salon']) && !isNullOrEmpty(rawData['salon_staff'][0]['salon']['service'])) {
  //           final salonStaff = List.from(rawData['salon_staff']).firstWhere((element) => element['user_id'].toString() == localId, orElse: () => rawData['salon_staff'][0]);

  //           staffSalon = salonStaff['salon'];
  //           // staffService = staffSalon!['service'][0];

  //           // loop on the user salon services to get all the services ids
  //           for (var i = 0; i < staffSalon!['service'].length; i++) {
  //             for (var inStaffService in List.from(staffSalon['service'][i]['staff_service'])) {
  //               for (var inStaffMember in List.from(inStaffService['staff'])) {
  //                 if (inStaffMember['id'].toString() == localId.toString()) {
  //                   // DevLogger.log('=-=-=-=-=-=-=-=-=-=-=-=-==-=-');
  //                   // DevLogger.log(i.toString());
  //                   // DevLogger.log(inStaffMember.toString());
  //                   // DevLogger.log('=-=-=-=-=-=-=-=-=-=-=-=-==-=-');
  //                   staffServices.add(staffSalon['service'][i]);
  //                 }
  //               }
  //             }
  //           }
  //           //------------

  //           // int serviceId = staffService!['id'];

  //           for (var staffService in staffServices) {
  //             int serviceId = staffService['id'];
  //             DevLogger.log('===================dddd==========================================================================================');
  //             DevLogger.log(serviceId.toString());
  //             DevLogger.log('=============================================================================================================');
  //             final resp = await SPAHttpClient().post('/getBookingByServiceId', body: {"service_id": "$serviceId"});
  //             responses.add(resp);
  //           }
  //         } else {
  //           throw "data null";
  //         }
  //       } else {
  //         throw "status code is ${serviceByUserIdResponse.statusCode} for serviceByUserIdResponse";
  //       }
  //     } else {
  //       throw "Role is indefined";
  //     }

  //     if (responses.isNotEmpty) {
  //       for (var i = 0; i < responses.length; i++) {
  //         final http.Response response = responses[i];
  //         final staffService = staffServices[i];
  //         if (response.statusCode == 200 || response.statusCode == 201) {
  //           final Map<String, dynamic> data = json.decode(response.body);

  //           if (data['booking'] != null) {
  //             List<dynamic> salons = data['booking'];

  //             // DevLogger.log(salons.toString());
  //             List<Reservation> latestPlaces = salons.map((booking) {
  //               String dateString = booking['created_at'];
  //               DateTime dateTime = DateTime.parse(dateString);
  //               String formattedDate = DateFormat('dd MMMM y', 'fr_FR').format(dateTime);
  //               // DevLogger.log('id: ${booking['id']}');
  //               // DevLogger.log('emailStaff: ${(booking['user'] ?? booking['user_offline'])['email']}');
  //               // DevLogger.log('folderNumber: ${(staffService ?? booking['service'])['name']}');
  //               // DevLogger.log('nameStaff: ${booking['staff']['name']}');
  //               // DevLogger.log('startAt: ${booking['start_at'].toString().substring(0, 16)}');
  //               // DevLogger.log('phoneNumberStaff: ${(booking['user'] ?? booking['user_offline'])['name']}');
  //               // DevLogger.log('img: $apiurl/storage/');
  //               // DevLogger.log('address: ${booking['at_address'].toString() == 'salon' ? "Réservation au salon" : "Réservation au client"}');
  //               // DevLogger.log('name: ${(staffSalon ?? booking['service']['salon'])['name']}');
  //               // DevLogger.log('bookingStatus: ${booking['booking_status']}');
  //               // DevLogger.log('date: $formattedDate');
  //               // DevLogger.log('description: ${booking['description']}');
  //               // DevLogger.log('price: 0');
  //               // DevLogger.log('reservationNumber: ${(booking['user'] ?? booking['user_offline'])['phone_number']}');
  //               // DevLogger.log('paymentStatus: ${booking['payment_status']}');
  //               return Reservation(
  //                 id: booking['id'].toString(),
  //                 serviceId: (staffService ?? booking['service'])['id'].toString(),
  //                 staffId: booking['staff_id'].toString(),
  //                 emailStaff: (booking['user'] ?? booking['user_offline'])['email'].toString(),
  //                 folder_number: (staffService ?? booking['service'])['name'].toString(),
  //                 nameStaff: booking['staff']['name'].toString(),
  //                 start_at: booking['start_at'].toString().substring(0, 16),
  //                 phone_numberStaff: (booking['user'] ?? booking['user_offline'])['name'].toString(),
  //                 img: "$apiurl/storage/",
  //                 adress: booking['at_address'].toString() == 'salon' ? "Réservation au salon" : "Réservation au client",
  //                 name: (staffSalon ?? booking['service']['salon'])['name'].toString(),
  //                 bookingStatus: booking['booking_status'].toString(),
  //                 date: formattedDate,
  //                 description: booking['description'].toString(),
  //                 price: '0',
  //                 reservationNumber: (booking['user'] ?? booking['user_offline'])['phone_number'].toString(),
  //                 payment_status: booking['payment_status'].toString(),
  //                 created_at: booking['created_at'],
  //               );
  //             }).toList();
  //             latestPlaces = latestPlaces.reversed.toList();
  //             latestPlaces = latestPlaces.where((res) => res.nameStaff.toLowerCase() == _prefs.getString('name')!.toLowerCase()).toList();
  //             setState(() {
  //               if (placeses_filtred.isNotEmpty) {
  //                 for (var p in latestPlaces) {
  //                   if (placeses_filtred.map((e) => e.id).contains(p.id) == false) {
  //                     placeses_filtred.add(p);
  //                   }
  //                 }
  //               } else {
  //                 placeses_filtred = latestPlaces;
  //               }
  //               showAdditionalInfoList = List.generate(placeses_filtred.length, (index) => false);
  //               placeses = latestPlaces;
  //             });
  //             DevLogger.log('Latest bookings count: ${placeses_filtred.length}');
  //           } else {
  //             DevLogger.log('Error: ${response.statusCode}');
  //           }
  //         }
  //       }
  //     } else if (theResponse != null) {
  //       if (theResponse.statusCode == 200 || theResponse.statusCode == 201) {
  //         final Map<String, dynamic> data = json.decode(theResponse.body);

  //         if (data['booking'] != null) {
  //           List<dynamic> salons = data['booking'];

  //           // DevLogger.log(salons.toString());
  //           List<Reservation> latestPlaces = salons.map((booking) {
  //             String dateString = booking['created_at'];
  //             DateTime dateTime = DateTime.parse(dateString);
  //             String formattedDate = DateFormat('dd MMMM y', 'fr_FR').format(dateTime);
  //             // DevLogger.log('id: ${booking['id']}');
  //             // DevLogger.log('emailStaff: ${(booking['user'] ?? booking['user_offline'])['email']}');
  //             // DevLogger.log('folderNumber: ${(staffService ?? booking['service'])['name']}');
  //             // DevLogger.log('nameStaff: ${booking['staff']['name']}');
  //             // DevLogger.log('startAt: ${booking['start_at'].toString().substring(0, 16)}');
  //             // DevLogger.log('phoneNumberStaff: ${(booking['user'] ?? booking['user_offline'])['name']}');
  //             // DevLogger.log('img: $apiurl/storage/');
  //             // DevLogger.log('address: ${booking['at_address'].toString() == 'salon' ? "Réservation au salon" : "Réservation au client"}');
  //             // DevLogger.log('name: ${(staffSalon ?? booking['service']['salon'])['name']}');
  //             // DevLogger.log('bookingStatus: ${booking['booking_status']}');
  //             // DevLogger.log('date: $formattedDate');
  //             // DevLogger.log('description: ${booking['description']}');
  //             // DevLogger.log('price: 0');
  //             // DevLogger.log('reservationNumber: ${(booking['user'] ?? booking['user_offline'])['phone_number']}');
  //             // DevLogger.log('paymentStatus: ${booking['payment_status']}');
  //             return Reservation(
  //               id: booking['id'].toString(),
  //               serviceId: (staffService ?? booking['service'])['id'].toString(),
  //               staffId: booking['staff_id'].toString(),
  //               emailStaff: (booking['user'] ?? booking['user_offline'])['email'].toString(),
  //               folder_number: (staffService ?? booking['service'])['name'].toString(),
  //               nameStaff: booking['staff']['name'].toString(),
  //               start_at: booking['start_at'].toString().substring(0, 16),
  //               phone_numberStaff: (booking['user'] ?? booking['user_offline'])['name'].toString(),
  //               img: "$apiurl/storage/",
  //               adress: booking['at_address'].toString() == 'salon' ? "Réservation au salon" : "Réservation au client",
  //               name: (staffSalon ?? booking['service']['salon'])['name'].toString(),
  //               bookingStatus: booking['booking_status'].toString(),
  //               date: formattedDate,
  //               description: booking['description'].toString(),
  //               price: '0',
  //               reservationNumber: (booking['user'] ?? booking['user_offline'])['phone_number'].toString(),
  //               payment_status: booking['payment_status'].toString(),
  //               created_at: booking['created_at'],
  //             );
  //           }).toList();
  //           latestPlaces = latestPlaces.reversed.toList();
  //           setState(() {
  //             placeses_filtred = latestPlaces;
  //             showAdditionalInfoList = List.generate(placeses_filtred.length, (index) => false);
  //             placeses = latestPlaces;
  //           });
  //           DevLogger.log('Latest bookings count: ${placeses_filtred.length}');
  //         } else {
  //           DevLogger.log('Error: ${theResponse.statusCode}');
  //         }
  //       }
  //     }
  //   } catch (error) {
  //     DevLogger.log('=============================================================================================================');
  //     DevLogger.log('Error: $error');
  //     DevLogger.log('=============================================================================================================');
  //   }
  //   setState(() {
  //     loading = false;
  //   });
  // }

  late SharedPreferences _prefs;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // _loadLanguage();

    // _fetchAndStoreBookingDetails();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (_) => ReservationsProvider(),
        builder: (context, _) {
          return Scaffold(
            key: _scaffoldKey,
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Book()),
                );
              },
              label: Text(('Ajouter une réservation'),
                  style: TextStyle(color: Colors.white)),
              icon: Icon(Icons.add, color: Colors.white),
              backgroundColor: MainColor,
              elevation: 4.0,
            ),
            appBar: AppBar(
              backgroundColor: MainColor,
              title: Text(('Liste des réservations').tr(context)),
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => dashboard()),
                    );
                  },
                  icon: Icon(
                    Icons.home,
                  ),
                ),
                // NavBar()
              ],
            ),
            drawer: CustomDrawer(
              currentPage: 3,
            ),
            body: PopScope(
              canPop: false,
              onPopInvoked: (popped) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => dashboard()),
                );
              },
              child: Consumer<ReservationsProvider>(
                  builder: (context, reservationStateProvider, _) {
                return SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: reservationStateProvider.loading
                            ? Center(
                                child: JumpingDots(
                                  color: MainColor,
                                  radius: 10,
                                  numberOfDots: 3,
                                  animationDuration:
                                      Duration(milliseconds: 200),
                                ),
                              )
                            : reservationStateProvider.reservations.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.info_outline,
                                            size: 48,
                                            color: MainColor,
                                          ),
                                          SizedBox(height: 16),
                                          Text(
                                            ('Aucun réservations disponible')
                                                .tr(context),
                                            style: TextStyle(
                                              fontSize: 18,
                                              color: MainColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : ListView(
                                    children: [
                                      SizedBox(height: 25),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 12.0),
                                          child: Text(
                                            "${reservationStateProvider.reservations.length} ${'Réservations'.tr(context)}",
                                            textAlign: TextAlign.start,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium!
                                                .copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: MainColor,
                                                ),
                                          ),
                                        ),
                                      ),
                                      ListView.separated(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16.0),
                                        itemCount: reservationStateProvider
                                            .reservations.length,
                                        separatorBuilder:
                                            (BuildContext context, int index) {
                                          return Container(
                                            height: 15,
                                            // child: Divider(),
                                            color: Color(0xFFF5F5F5),
                                          );
                                        },
                                        itemBuilder: (context, index) {
                                          return ReservationInfoCard(
                                              reservation:
                                                  reservationStateProvider
                                                      .reservations[index]);

                                          //                   GestureDetector(
                                          //                     onTap: () {
                                          //                       setState(() {
                                          //                         // Toggle the open/close state for the tapped item
                                          //                         showAdditionalInfoList[index] = !showAdditionalInfoList[index];
                                          //                       });
                                          //                     },
                                          //                     child: Container(
                                          //                       margin: const EdgeInsets.only(bottom: 16),
                                          //                       padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 16),
                                          //                       decoration: BoxDecoration(
                                          //                         color: Colors.white,
                                          //                         borderRadius: BorderRadius.circular(10),
                                          //                         border: Border.all(
                                          //                           color: MainColor,
                                          //                           width: 1,
                                          //                         ),
                                          //                         boxShadow: [
                                          //                           BoxShadow(
                                          //                             color: Colors.grey.withOpacity(0.5),
                                          //                             spreadRadius: 2,
                                          //                             blurRadius: 5,
                                          //                             offset: const Offset(0, 3),
                                          //                           ),
                                          //                         ],
                                          //                       ),
                                          //                       child: Column(
                                          //                         crossAxisAlignment: CrossAxisAlignment.start,
                                          //                         children: [
                                          //                           buildReservationItem(Icons.account_balance, translate('Salon'), placeses_filtred[index].name),
                                          //                           buildReservationItem(Icons.room_service, translate('Service'), placeses_filtred[index].folder_number),
                                          //                           buildReservationItem(Icons.person, translate('Staff'), placeses_filtred[index].nameStaff),
                                          //                           if (showAdditionalInfoList[index]) // Show additional info if open
                                          //                             ...[
                                          //                             buildReservationItem(Icons.people, translate('Client'), placeses_filtred[index].phone_numberStaff),
                                          //                             buildReservationItem(Icons.confirmation_number, translate('Numéro'), placeses_filtred[index].phone_numberStaff.toString()),
                                          //                             buildReservationItem(Icons.assignment_turned_in, translate('Statut'), placeses_filtred[index].bookingStatus),
                                          //                             buildReservationItem(Icons.location_on, translate('Adresse de réservation'), placeses_filtred[index].adress),
                                          //                             buildReservationItem(Icons.calendar_today, translate('Date de réservation'), placeses_filtred[index].date),
                                          //                           ],
                                          //                           Row(
                                          //                             children: [
                                          //                               Spacer(),
                                          //                               showAdditionalInfoList[index]
                                          //                                   ? Container(
                                          //                                       height: 30,
                                          //                                       child: ElevatedButton.icon(
                                          //                                         onPressed: () {
                                          //                                           /*Navigator.push(
                                          //   context,
                                          //   MaterialPageRoute(builder: (context) => edit_salon_availability()),
                                          // );*/
                                          //                                           showChangeStatusDialog(context, placeses_filtred[index].id, placeses_filtred[index].bookingStatus, (value) {
                                          //                                             setState(() {
                                          //                                               showAdditionalInfoList[index] = !showAdditionalInfoList[index];
                                          //                                             });
                                          //                                           });
                                          //                                         },
                                          //                                         icon: Icon(Icons.edit, size: 15),
                                          //                                         label: Text(
                                          //                                           translate('Modifier'),
                                          //                                           style: TextStyle(fontSize: 14),
                                          //                                         ),
                                          //                                         style: ElevatedButton.styleFrom(
                                          //                                           backgroundColor: MainColor,
                                          //                                           shape: RoundedRectangleBorder(
                                          //                                             borderRadius: BorderRadius.circular(10), // Adjust the border radius
                                          //                                           ),
                                          //                                         ),
                                          //                                       ))
                                          //                                   : Container(
                                          //                                       height: 30,
                                          //                                       child: ElevatedButton.icon(
                                          //                                         onPressed: () {
                                          //                                           setState(() {
                                          //                                             // Toggle the open/close state for the tapped item
                                          //                                             showAdditionalInfoList[index] = !showAdditionalInfoList[index];
                                          //                                           });
                                          //                                         },
                                          //                                         icon: Icon(Icons.visibility, size: 15),
                                          //                                         label: Text(
                                          //                                           translate('Details'),
                                          //                                           style: TextStyle(fontSize: 14),
                                          //                                         ),
                                          //                                         style: ElevatedButton.styleFrom(
                                          //                                           backgroundColor: Color.fromARGB(255, 41, 113, 43),
                                          //                                           shape: RoundedRectangleBorder(
                                          //                                             borderRadius: BorderRadius.circular(10), // Adjust the border radius
                                          //                                           ),
                                          //                                         ),
                                          //                                       ))
                                          //                             ],
                                          //                           )
                                          //                         ],
                                          //                       ),
                                          //                     ),
                                          //                   );
                                        },
                                      ),
                                    ],
                                  ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          );
        });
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
            ('Modifier').tr(context),
            style: TextStyle(fontSize: 14),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: MainColor,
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

  void showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Material(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.white,
            elevation: 5.0,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                border: Border.all(
                  color: Color(0xFF005187),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Color(0xFF005187),
                    size: 50,
                  ),
                  SizedBox(height: 20),
                  Text(
                    ('Félicitations !').tr(context),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    ('Service bien cree').tr(context),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF005187),
                      ),
                      child: Text(
                        ('OK').tr(context),
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget dropdownWidget(BuildContext context, String dropdownValue,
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
          hint: Text("  Recus"),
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

  // void showChangeStatusDialog(BuildContext context, String id, String initialStatus, void Function(String) onChanged) {
  //   String newStatus = initialStatus; // Initialize newStatus with initialStatus

  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(15.0),
  //         ),
  //         content: StatefulBuilder(
  //           builder: (BuildContext context, StateSetter setState) {
  //             return Column(
  //               mainAxisSize: MainAxisSize.min,
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               children: [
  //                 buildTitle('Status'),
  //                 SizedBox(height: 15),
  //                 dropdownWidget(context, newStatus, (value) {
  //                   setState(() {
  //                     if (value != null) {
  //                       newStatus = value;
  //                     }
  //                   });
  //                 }),
  //               ],
  //             );
  //           },
  //         ),
  //         actions: <Widget>[
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop(initialStatus); // Return initialStatus when Cancel is pressed
  //             },
  //             child: Text('Annuler'),
  //           ),
  //           ElevatedButton(
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: MainColor,
  //               elevation: 0,
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(10),
  //               ),
  //             ),
  //             onPressed: () {
  //               Navigator.of(context).pop(newStatus);
  //               ChangeStatus(newStatus, id);
  //             },
  //             child: Text('Enregistrer'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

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

  // Future<void> ChangeStatus(String status, String id) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();

  //   String? authToken = "Bearer " + prefs.getString('authToken').toString();

  //   Map<String, String> headers = {
  //     'Authorization': authToken,
  //   };
  //   print(id);
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$apiurl/api/changeBookingstatus'),
  //       headers: headers,
  //       body: {"status": status, "booking_id": id},
  //     );
  //     print(response.body);
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       ElegantNotification.success(
  //         animationDuration: const Duration(milliseconds: 600),
  //         width: 360,
  //         position: Alignment.bottomCenter,
  //         animation: AnimationType.fromBottom,
  //         title: const Text('Success'),
  //         description: const Text('Status bien changer'),
  //         onDismiss: () {},
  //       ).show(context);

  //       print("POST request successful");
  //       print("Response: ${json.decode(response.body)['message']}");
  //       _fetchAndStoreBookingDetails();
  //     } else {
  //       ElegantNotification.error(
  //         animationDuration: const Duration(milliseconds: 600),
  //         width: 360,
  //         position: Alignment.bottomCenter,
  //         animation: AnimationType.fromBottom,
  //         title: const Text('Error'),
  //         description: Text(response.body),
  //         onDismiss: () {},
  //       ).show(context);
  //       print("POST request failed with status: ${response.statusCode}");
  //       print("Response: ${response.body}");
  //     }
  //   } catch (error) {
  //     ElegantNotification.error(
  //       animationDuration: const Duration(milliseconds: 600),
  //       width: 360,
  //       position: Alignment.bottomCenter,
  //       animation: AnimationType.fromBottom,
  //       title: const Text('Error'),
  //       description: Text(error.toString()),
  //       onDismiss: () {},
  //     ).show(context);
  //     print('Error: $error');
  //   }
  // }
}
