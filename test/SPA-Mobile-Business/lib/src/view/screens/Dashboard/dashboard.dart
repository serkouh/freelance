import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/constants/enums.dart';
import 'package:spabuisiness/src/models/reservation.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:spabuisiness/src/state/providers/reservations_provider.dart';
import 'package:spabuisiness/src/state/providers/subscription/subscription_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/wids_helper.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/local_widgets/cards.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/local_widgets/statistic_count_card.dart';
import 'package:spabuisiness/src/view/screens/Peaple/create_staff.dart';
import 'package:spabuisiness/src/view/screens/Reservations/Edit_reservation.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Reservations/local_widgets/reservation_info_card.dart';
import 'package:spabuisiness/src/view/screens/Salons/StepHome.dart';
import 'package:spabuisiness/src/view/screens/Services/CreateService.dart';
import '../../../../../translation/drawer_tr.dart';
import '../Logins/drawer.dart';

class dashboard extends StatefulWidget {
  @override
  _dashboardState createState() => _dashboardState();
}

class _dashboardState extends State<dashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  // List<Reservation> placeses = [];
  // List<bool> showAdditionalInfoList = [];

  // List<Reservation> placeses_filtred = [];
  // bool loading = true;

  // Future<void> _fetchAndStoreBookingDetails() async {
  //   try {
  //     String? localId = Prefs.getUserId();
  //     String userRole = Prefs.getUserRole();
  //     String authToken = Prefs.getAuthToken();
  //     // String? authToken = "Bearer " + prefs.getString('authToken').toString();
  //     http.Response? theResponse;
  //     List<http.Response> responses = [];
  //     Map? staffService;
  //     List staffServices = [];
  //     Map? staffSalon;
  //     if (userRole.toLowerCase() == 'spa owner') {
  //       theResponse = await SPAHttpClient().post('/getBookingBySpaOwnerId', includeUserIdInBody: true, headers: {'Authorization': 'Bearer $authToken'});
  //       DevLogger.log("Response: ${theResponse.statusCode} ${theResponse.body}");
  //     } else if (userRole.toLowerCase() == 'staff') {
  //       final http.Response serviceByUserIdResponse = await SPAHttpClient().post('/getServiceAndStaffAndSalonByUserId', body: {
  //         'user_id': localId,
  //         'role': userRole.toLowerCase(),
  //       }, headers: {
  //         'Authorization': 'Bearer $authToken'
  //       });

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
  //             final resp = await SPAHttpClient().post('/getBookingByServiceId', body: {"service_id": "$serviceId"}, headers: {'Authorization': 'Bearer $authToken'});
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

  //         DevLogger.log("Data: ${data}");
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

  //   DevLogger.log('Final Data: ${placeses_filtred}');
  //   setState(() {
  //     loading = false;
  //   });
  // }

  // late SharedPreferences _prefs;
  // String selectedLanguage = '';
  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
  //   });
  // }

  // Future<void> _saveLanguage(String language) async {
  //   setState(() {
  //     selectedLanguage = language;
  //   });
  //   await _prefs.setString('selectedLanguage', language);
  // }

  // String translate(String key) {
  //   if (selectedLanguage == "English") {
  //     return AllEnglish[key] ?? key;
  //   } else if (selectedLanguage == "Arabic") {
  //     print("i m selected");
  //     return AllArabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  @override
  void initState() {
    super.initState();
    // _loadLanguage();
    // _fetchAndStoreBookingDetails();
  }

  // String _selectedStatus = 'All';
  // List<String> _statuses = ['All', 'reçu', 'accepté', 'traité', 'annuler'];

  // List<Reservation> _filterReservations() {
  //   if (_selectedStatus == 'All') {
  //     return placeses_filtred;
  //   } else {
  //     return placeses_filtred.where((res) => res.bookingStatus.contains(_selectedStatus)).toList();
  //   }
  // }

  bool _isBackPressed = false;

  @override
  Widget build(BuildContext context) {
    final SubscriptionProvider subscriptionPackProvider =
        Provider.of<SubscriptionProvider>(context);
    return ChangeNotifierProvider(
        create: (_) => ReservationsProvider(),
        builder: (context, _) {
          return Scaffold(
            key: _scaffoldKey,
            appBar: AppBar(
              backgroundColor: MainColor,
              title: Text(("Tableau de bord").tr(context)),
              // actions: [NavBar()],
            ),
            drawer: CustomDrawer(currentPage: 7),
            bottomNavigationBar:
                (Prefs.getUserRole().toLowerCase() == 'spa owner')
                    ? BottomNavigationBar(
                        unselectedLabelStyle: TextStyle(color: Colors.white),
                        selectedLabelStyle: TextStyle(color: Colors.white),
                        selectedItemColor: Colors.white70,
                        unselectedItemColor: Colors.white70,
                        selectedFontSize: 10.0,
                        unselectedFontSize: 10.0,
                        backgroundColor: MainColor,
                        items: [
                          BottomNavigationBarItem(
                            backgroundColor: Colors.red,
                            icon: Image.asset(
                              'lib/assets/Screenshot 2024-03-15 115802.png',
                              height: 30,
                            ),
                            label: "Créez un salon".tr(context),
                          ),
                          BottomNavigationBarItem(
                            icon: Image.asset(
                              'lib/assets/Screenshot 2024-03-15 115932-Photoroom.png-Photoroom.png',
                              height: 30,
                            ),
                            label: "Créez un staff".tr(context),
                          ),
                          BottomNavigationBarItem(
                            icon: Image.asset(
                              'lib/assets/Screenshot 2024-03-15.png',
                              height: 30,
                            ),
                            label: "Créez un service".tr(context),
                          ),
                        ],
                        onTap: (int tappedIndex) {
                          if (tappedIndex == 0) {
                            if (subscriptionPackProvider.canCreateSalon) {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => StepHome()));
                            } else {
                              WidsHelper.showSubExeeded(context,
                                  resourceType: ResourceType.salon);
                            }
                          } else if (tappedIndex == 1) {
                            if (subscriptionPackProvider.canCreateStaff) {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => Create_Staff()));
                            } else {
                              WidsHelper.showSubExeeded(context,
                                  resourceType: ResourceType.staff);
                            }
                          } else if (tappedIndex == 2) {
                            if (subscriptionPackProvider.canCreateService) {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => ThreeStepForm()));
                            } else {
                              WidsHelper.showSubExeeded(context,
                                  resourceType: ResourceType.service);
                            }
                          }
                        },
                      )
                    : null,
            body: WillPopScope(
              onWillPop: () async {
                if (_isBackPressed) {
                  SystemNavigator.pop();
                  return false;
                } else {
                  _isBackPressed = true;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ('Appuyez à nouveau pour quitter').tr(context),
                      ),
                    ),
                  );
                  Timer(Duration(seconds: 2), () {
                    _isBackPressed = false;
                  });
                  return false;
                }
              },
              child: Consumer<ReservationsProvider>(
                  builder: (context, reservationsStateProvider, _) {
                return SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      if (Prefs.getUserRole().toLowerCase() == 'spa owner')
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
                          child: StatisticCountCard(),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                ("Liste réservations").tr(context) +
                                    (reservationsStateProvider.loading
                                        ? ""
                                        : " (${reservationsStateProvider.filterReservations().length})"),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: MainColor,
                                ),
                              ),
                            ),
                            if (!reservationsStateProvider.loading &&
                                reservationsStateProvider
                                    .reservations.isNotEmpty)
                              SizedBox(
                                width: 100,
                                height: 40,
                                child: DropdownButtonFormField(
                                  value:
                                      reservationsStateProvider.selectedStatus,
                                  style: TextStyle(color: Colors.white),
                                  padding: EdgeInsets.zero,
                                  decoration: InputDecoration(
                                    fillColor: Colors.white,
                                    filled: true,
                                    hintStyle: TextStyle(
                                        color: Colors
                                            .white), // Placeholder text color
                                    labelStyle: TextStyle(
                                        color: Colors
                                            .white), // Placeholder text color
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          10.0), // Set border radius
                                      borderSide: BorderSide(
                                          color:
                                              MainColor), // Remove border side
                                    ),
                                    hintText:
                                        'Select Status', // Placeholder text
                                    // hintStyle: TextStyle(color: Colors.white), // Placeholder text color
                                    contentPadding: EdgeInsets.only(
                                        left: 10.0,
                                        top: 0,
                                        bottom: 0,
                                        right: 0), // Remove content padding
                                  ),
                                  onChanged: (newValue) {
                                    setState(() {
                                      reservationsStateProvider.selectedStatus =
                                          newValue.toString();
                                    });
                                  },
                                  items: reservationsStateProvider.statuses
                                      .map((status) {
                                    return DropdownMenuItem(
                                      value: status,
                                      child: Text(
                                        (status.substring(0, 1).toUpperCase() +
                                                status
                                                    .substring(1)
                                                    .toLowerCase())
                                            .tr(context),
                                        style: TextStyle(
                                            color: status ==
                                                    reservationsStateProvider
                                                        .selectedStatus
                                                ? MainColor
                                                : Colors.black),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                          ],
                        ),
                      ),
                      reservationsStateProvider.loading
                          ? Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  JumpingDots(
                                    color: MainColor,
                                    radius: 10,
                                    numberOfDots: 3,
                                    animationDuration:
                                        Duration(milliseconds: 200),
                                  ),
                                ],
                              ),
                            )
                          : reservationsStateProvider
                                  .filterReservations()
                                  .isEmpty
                              ? Expanded(
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          size: 48,
                                          color: MainColor.withOpacity(0.8),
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
                              : Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border(
                                        top: BorderSide(
                                          color: MainColor.withOpacity(0.1),
                                          width: 0.5,
                                        ),
                                      ),
                                    ),
                                    child: ListView.separated(
                                      addAutomaticKeepAlives: true,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16.0),
                                      itemCount: reservationsStateProvider
                                          .filterReservations()
                                          .length,
                                      itemBuilder: (context, index) {
                                        Reservation res =
                                            reservationsStateProvider
                                                .filterReservations()[index];
                                        DevLogger.log("Status changed");
                                        return ReservationInfoCard(
                                            reservation: res);
                                      },
                                      separatorBuilder:
                                          (BuildContext context, int index) {
                                        return Container(
                                          height: 15,
                                          // child: Divider(),
                                          color: Color(0xFFF5F5F5),
                                        );
                                      },
                                    ),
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
}
