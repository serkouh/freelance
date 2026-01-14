import 'dart:convert';

import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/models/reservation.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:spabuisiness/src/state/providers/settings/selected_lang_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart' as dash;
import 'package:spabuisiness/src/view/screens/Reservations/local_widgets/reservation_info_card.dart';
import 'package:spabuisiness/src/view/screens/Reservations/oneday.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Services/serviceModel.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_calendar/calendar.dart' as sf;
import '../Logins/drawer.dart';
import 'package:intl/intl.dart';

DateTime get _now => DateTime.now();

typedef StaffData = Map<String, dynamic>;

class Calender extends StatefulWidget {
  @override
  _CalenderState createState() => _CalenderState();
}

class _CalenderState extends State<Calender> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  EventController event_controller = EventController();
  bool isLoading = true;
  List<DayScheduleboom> _salonData = [];
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  DateTime _selectedDate = DateTime.now();
  List<Reservation> placeses = [];
  List<Reservation> placeses_filtred = [];
  bool loading = false;
  List<CalendarEventData> _events = [];

  List<Salon> allsallons = []; // aka: salons
  List<ServiceModel> allServices = []; //aka: services
  List<StaffData> allStaff = []; //aka: staff of the selected service

  fetchalll() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      if (Prefs.getUserRole().toLowerCase() == 'spa owner') {
        allsallons = await fetchSalons(
            int.parse(_prefs.getString('id').toString()), 'spaOwner');
        /* allsallons =
            allsallons.where((sallon) => sallon.accepted == 1).toList();*/
        // for (Salon salon in allsallons) {
        //   DevLogger.log('=-=====================');
        //   DevLogger.log(salon.name);
        // }
        if (allsallons.isNotEmpty) {
          // for (var sallon in allsallons) {
          //   await GetServiceById(sallon.id.toString(), sallon.name);
          // }

          Salon selectedSalon = allsallons[0]; // Start with the first salon

          for (var salon in allsallons) {
            // Check if the current salon has more staff members
            if (salon.StaffMember2s.length >
                selectedSalon.StaffMember2s.length) {
              selectedSalon =
                  salon; // Update to the salon with more staff members
            }
          }

          // Call GetServiceById with the selected salon
          await GetServiceById(selectedSalon.id.toString(), selectedSalon.name);

          // if (allServices.isNotEmpty) {
          //   await getStaffByServiceById(allServices[0].id);
          // }
          await getStaffBySallonId(allsallons.first.id);
        }

        setState(() {
          salonDropdownValue = allsallons[0];
          dropdownValue = allServices[0];
          staffDropdownValue = allStaff[0];
        });
        _fetchAndStoreBookingDetails(dropdownValue!.id.toString());
        getgreydays();
      } else {
        // for staff
        try {
          final url =
              Uri.parse('$apiurl/api/getServiceAndStaffAndSalonByUserId');
          final response = await http.post(
            url,
            body: jsonEncode({
              'user_id': Prefs.getUserId(),
              'role': Prefs.getUserRole(),
            }),
            headers: {
              'Content-Type': 'application/json',
            },
          );
          if (response.statusCode == 200 || response.statusCode == 201) {
            final Map<String, dynamic> rawData = jsonDecode(response.body);

            final Map<String, dynamic> salonData =
                List.from(rawData['salon_staff']).firstWhere(
              (element) => element['user_id'].toString() == Prefs.getUserId(),
              orElse: () => rawData['salon_staff'][0],
            )['salon'];

            DevLogger.log("salon data:");
            DevLogger.log(salonData.toString());
            allsallons = [
              Salon.fromJson(salonData, forStaff: true),
            ];

            if (allsallons.isNotEmpty) {
              // for (var sallon in allsallons) {
              //   await GetServiceById(sallon.id.toString(), sallon.name);
              // }

              await GetServiceById(
                  allsallons[0].id.toString(), allsallons[0].name);

              // setState(() {
              //   final staff = [
              //     {'name': Prefs.getUserName(), 'media': defaultProfileImage, 'id': Prefs.getUserId()}
              //   ];
              //   allStaff = staff;
              //   staffDropdownValue = allStaff.isEmpty ? null : allStaff.first;
              // });

              // if (allServices.isNotEmpty) {
              //   await getStaffByServiceById(allServices[0].id);
              // }
              await getStaffBySallonId(allsallons.first.id);
            }

            setState(() {
              salonDropdownValue = allsallons[0];
              dropdownValue = allServices[0];
              staffDropdownValue = allStaff[0];
            });
            _fetchAndStoreBookingDetails(dropdownValue!.id.toString());
            getgreydays();
          } else {
            throw Exception('Failed to fetch salons for staff');
          }
        } catch (e) {}
      }
    } catch (e) {
      DevLogger.log(e.toString());
    }
    setState(() {
      isLoading = false;
    });
  }

  getStaffBySallonId(int serviceId) async {
    DevLogger.log(serviceId);
    try {
      http.Response response =
          await SPAHttpClient().get('/getStaffBySalon/$serviceId');
      DevLogger.log(response.body);
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status']) {
          DevLogger.log("Hello -----------------------------------------");
          List<StaffData> staff =
              List.from(responseData['message']).map((rawStaff) {
            final retVal = {
              'id': rawStaff['user']['id'],
              'media':
                  defaultProfileImage, //rawStaff['user']['media'].toString().isNotEmpty ? rawStaff['media'] : defaultProfileImage,
              'name': rawStaff['user']['name'],
            };
            return retVal;
          }).toList();
          // DevLogger.log("Hello 2-----------------------------------------");
          // DevLogger.log("Hi " + staff.toString());
          // DevLogger.log("Hello 3-----------------------------------------");
          if (Prefs.getUserRole().toLowerCase() == 'staff') {
            staff = staff
                .where((staff) => staff['id'].toString() == Prefs.getUserId())
                .toList();
          }

          setState(() {
            allStaff = staff;
            staffDropdownValue = allStaff.isEmpty ? null : allStaff.first;
          });
        }
      } else {
        throw "Not a 200 response";
      }
    } catch (e) {
      DevLogger.log(e.toString());
    }
  }

  getStaffByServiceById(int serviceId) async {
    DevLogger.log(serviceId);
    try {
      http.Response response = await SPAHttpClient()
          .post('/getStaff', body: {"service_id": serviceId.toString()});
      DevLogger.log(response.body);
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status']) {
          DevLogger.log("Hello -----------------------------------------");
          List<StaffData> staff =
              List.from(responseData['staff']).map((rawStaff) {
            final retVal = {
              'id': rawStaff['id'],
              'media': rawStaff['media'].toString().isNotEmpty
                  ? rawStaff['media']
                  : defaultProfileImage,
              'name': rawStaff['name'],
            };
            return retVal;
          }).toList();
          // DevLogger.log("Hello 2-----------------------------------------");
          // DevLogger.log("Hi " + staff.toString());
          // DevLogger.log("Hello 3-----------------------------------------");
          if (Prefs.getUserRole().toLowerCase() == 'staff') {
            staff = staff
                .where((staff) => staff['id'].toString() == Prefs.getUserId())
                .toList();
          }

          setState(() {
            allStaff = staff;
            staffDropdownValue = allStaff.isEmpty ? null : allStaff.first;
          });
        }
      } else {
        throw "Not a 200 response";
      }
    } catch (e) {
      DevLogger.log(e.toString());
    }
  }

  Future<List<Salon>> fetchSalons(int userId, String role) async {
    final url = Uri.parse('$apiurl/api/getSalonBySpaowner');
    final response = await http.post(
      url,
      body: jsonEncode({
        'user_id': userId,
        'role': role,
      }),
      headers: {
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      final List<dynamic> salonData = responseData['salon'];

      return salonData.map((salonJson) {
        return Salon.fromJson(salonJson);
      }).toList();
    } else {
      throw Exception('Failed to fetch salons');
    }
  }

  // Future _loadLanguage() async {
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
  //     return AllArabic[key] ?? key;
  //   } else {
  //     return key;
  //   }
  // }

  @override
  void initState() {
    super.initState();
    // _loadLanguage();
    fetchalll();
  }

  @override
  void dispose() {
    event_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    DateTime minMonth = DateTime(DateTime.now().year, DateTime.now().month - 2);
    DateTime maxMonth = DateTime(DateTime.now().year, DateTime.now().month + 3);
    return WillPopScope(
      onWillPop: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => dash.dashboard()),
        );
        return Future.value(false);
      },
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: MainColor,
          title: Text('Calendrier'.tr(context)),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => dash.dashboard()),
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
          currentPage: 4,
        ),
        body: isLoading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  JumpingDots(
                    color: MainColor,
                    radius: 10,
                    numberOfDots: 3,
                    animationDuration: Duration(milliseconds: 200),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /*
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${_selectedDate.month}/${_selectedDate.year}",
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(Icons.calendar_today, color: MainColor),
                  onPressed: () => _selectDate(context),
                ),
              ],
            ),
            SizedBox(height: 1),*/

                  Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: MainColor.withOpacity(0.9),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 10),
                        Text(
                          "Filtrer par".tr(context),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium!
                              .copyWith(color: Colors.white),
                        ),
                        SizedBox(height: 10.0),
                        Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 6.0, horizontal: 10.0),
                          decoration: BoxDecoration(
                            color: Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(
                              color: Colors.white,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(3.0),
                                      margin: EdgeInsets.only(right: 5.0),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: MainColor,
                                      ),
                                      child: Icon(
                                        Icons.place_rounded,
                                        color: Colors.white,
                                        size: 15,
                                      ),
                                    ),
                                    _buildTitle(
                                        ('Salon'.tr(context)).tr(context)),
                                  ],
                                ),
                              ),
                              SalonDropdownwidget(),
                            ],
                          ),
                        ),
                        SizedBox(height: 10.0),
                        Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 6.0, horizontal: 10.0),
                          decoration: BoxDecoration(
                            color: Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(
                              color: Colors.white,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(3.0),
                                      margin: EdgeInsets.only(right: 5.0),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: MainColor,
                                      ),
                                      child: Icon(
                                        Icons.spa_rounded,
                                        color: Colors.white,
                                        size: 15,
                                      ),
                                    ),
                                    _buildTitle(
                                        ('Service'.tr(context)).tr(context)),
                                  ],
                                ),
                              ),
                              Dropdownwidget(),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
                        Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 6.0, horizontal: 10.0),
                          decoration: BoxDecoration(
                            color: Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(
                              color: Colors.white,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(3.0),
                                      margin: EdgeInsets.only(right: 5.0),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: MainColor,
                                      ),
                                      child: Icon(
                                        Icons.person_rounded,
                                        color: Colors.white,
                                        size: 15,
                                      ),
                                    ),
                                    _buildTitle(
                                        ('Personnel'.tr(context)).tr(context)),
                                  ],
                                ),
                              ),
                              StaffDropdownwidget(),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
                        // Center(
                        //     child: Container(
                        //   width: 200,
                        //   padding: EdgeInsets.all(10),
                        //   decoration: BoxDecoration(
                        //     color: MainColor,
                        //     borderRadius: BorderRadius.circular(10),
                        //   ),
                        //   child: Row(
                        //     mainAxisAlignment: MainAxisAlignment.center,
                        //     children: [
                        //       Icon(
                        //         Icons.calendar_today,
                        //         color: Colors.white,
                        //         size: 20,
                        //       ),
                        //       SizedBox(width: 8),
                        //       Text(
                        //         "${_selectedDate.month}/${_selectedDate.year}",
                        //         style: TextStyle(
                        //           fontSize: 16,
                        //           fontWeight: FontWeight.bold,
                        //           color: Colors.white,
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // )),
                      ],
                    ),
                  ),
                  Expanded(
                    child: FutureBuilder(
                        future: getAvailableDays(staffDropdownValue?['id'] ?? 0,
                            dropdownValue?.id ?? 0),
                        builder: (BuildContext context, snap) {
                          final bool _hasData =
                              snap.hasData ? snap.data != null : false;
                          if (_hasData) {
                            final availalbleDatesForBooking = snap.data!;
                            return MonthView(
                              controller: EventController()..addAll(_events),
                              headerStyle: HeaderStyle(
                                headerTextStyle: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              showBorder: false,
                              cellBuilder:
                                  (date, events, isToday, isInMonth, value) {
                                bool isPast =
                                    date.month <= DateTime.now().month &&
                                        date.day < DateTime.now().day;
                                bool isMondayOrFriday = doesDateExist(date);
                                bool isDayAvailableForBooking =
                                    availalbleDatesForBooking.any((day) {
                                  bool availalble = (day.year == date.year &&
                                      day.month == date.month &&
                                      day.day == date.day);
                                  return availalble;
                                });
                                // DevLogger.log("Is ${date.toString()} Availble: $isDayAvailableForBooking, is Past: $isPast, is Mon or Fri $isMondayOrFriday");
                                return GestureDetector(
                                  onTap: () async {
                                    List<Reservation> bookingResList = [];
                                    final theDate =
                                        "${date.day}-${date.month}-${date.year}";
                                    final bookingDates = placeses
                                        .map((place) =>
                                            "${DateTime.parse(place.starts_at!).day}-${DateTime.parse(place.starts_at!).month}-${DateTime.parse(place.starts_at!).year}")
                                        .toList();

                                    for (var place in placeses) {
                                      final placeBooking =
                                          "${DateTime.parse(place.starts_at!).day}-${DateTime.parse(place.starts_at!).month}-${DateTime.parse(place.starts_at!).year}";
                                      if (placeBooking == theDate) {
                                        bookingResList.add(place);
                                      }
                                    }
                                    if (bookingResList.isNotEmpty && !isPast) {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return Dialog(
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(
                                                maxHeight:
                                                    MediaQuery.of(context)
                                                            .size
                                                            .height *
                                                        0.6,
                                              ),
                                              child: Stack(
                                                clipBehavior: Clip.none,
                                                children: [
                                                  SingleChildScrollView(
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        SizedBox(height: 20.0),
                                                        Text(
                                                          "Liste des réservations"
                                                              .tr(context,
                                                                  listen:
                                                                      false),
                                                        ),
                                                        SizedBox(height: 10.0),
                                                        ...bookingResList.map(
                                                          (ress) {
                                                            return Column(
                                                              children: [
                                                                ReservationInfoCard(
                                                                  reservation:
                                                                      ress,
                                                                  expanded:
                                                                      true,
                                                                  showTodayChip:
                                                                      false,
                                                                  sallonName:
                                                                      salonDropdownValue!
                                                                          .name,
                                                                  serviceName:
                                                                      dropdownValue!
                                                                          .title,
                                                                ),
                                                                Divider(
                                                                    height: 20),
                                                              ],
                                                            );
                                                          },
                                                        ),
                                                        SizedBox(height: 40.0),
                                                      ],
                                                    ),
                                                  ),
                                                  Positioned(
                                                    bottom: 0,
                                                    left: 10,
                                                    right: 10,
                                                    child: ElevatedButton.icon(
                                                      onPressed: () async {
                                                        Navigator.pop(context);
                                                        if (!isMondayOrFriday &&
                                                            isDayAvailableForBooking) {
                                                          DevLogger.log(
                                                              convertToAppointments(
                                                                  date));
                                                          await showDialog(
                                                            context: context,
                                                            builder:
                                                                (BuildContext
                                                                    context) {
                                                              // String id = '0';
                                                              // if (dropdownValue != null) {
                                                              //   id = dropdownValue!.id.toString();
                                                              // }
                                                              print("salon id : " +
                                                                  dropdownValue!
                                                                      .salonID
                                                                      .toString());
                                                              return DayScheduleDialog(
                                                                bookings:
                                                                    bookingResList,
                                                                salon:
                                                                    salonDropdownValue!,
                                                                staff:
                                                                    dropdownValue!,
                                                                staffMemberId:
                                                                    staffDropdownValue![
                                                                        'id'],
                                                                date: date,
                                                                scedule:
                                                                    findDayScheduleboomByDayName(
                                                                        date),
                                                                appointments:
                                                                    convertToAppointments(
                                                                        date),
                                                              );
                                                            },
                                                          );
                                                          if (dropdownValue !=
                                                              null) {
                                                            _fetchAndStoreBookingDetails(
                                                                dropdownValue!
                                                                    .id
                                                                    .toString());
                                                          }
                                                        } else {
                                                          _showErrorToast();
                                                        }
                                                      },
                                                      icon: Icon(
                                                        Icons.add,
                                                        color: Colors.white,
                                                      ),
                                                      label: Text(
                                                        "ajouter une réservation"
                                                            .tr(context),
                                                      ),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ), // Corrected parameter name
                                          );
                                        },
                                      );
                                    } else if (!isPast &&
                                        !isMondayOrFriday &&
                                        isDayAvailableForBooking) {
                                      DevLogger.log(
                                          convertToAppointments(date));
                                      await showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          // String id = '0';
                                          // if (dropdownValue != null) {
                                          //   id = dropdownValue!.id.toString();
                                          // }
                                          print("salon id : " +
                                              dropdownValue!.salonID
                                                  .toString());
                                          return DayScheduleDialog(
                                            bookings: bookingResList,
                                            salon: salonDropdownValue!,
                                            staff: dropdownValue!,
                                            staffMemberId:
                                                staffDropdownValue!['id'],
                                            date: date,
                                            scedule:
                                                findDayScheduleboomByDayName(
                                                    date),
                                            appointments:
                                                convertToAppointments(date),
                                          );
                                        },
                                      );
                                      if (dropdownValue != null) {
                                        _fetchAndStoreBookingDetails(
                                            dropdownValue!.id.toString());
                                      }
                                    } else {
                                      _showErrorToast();
                                    }
                                  },
                                  child: AspectRatio(
                                    aspectRatio: 1 / 1,
                                    child: Container(
                                      height: 30,
                                      width: 30,
                                      decoration: BoxDecoration(
                                        color: isPast ||
                                                isMondayOrFriday ||
                                                !isDayAvailableForBooking
                                            ? Colors.grey[300]
                                            : events.isNotEmpty
                                                ? Colors.green[300]
                                                : Colors.green[20],
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Container(
                                            height: 30,
                                            decoration: BoxDecoration(
                                              color: isToday ? MainColor : null,
                                              shape: isToday
                                                  ? BoxShape.circle
                                                  : BoxShape.rectangle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                "${date.day}",
                                                style: TextStyle(
                                                  color: isToday
                                                      ? Colors.white
                                                      : !isInMonth
                                                          ? Colors.black26
                                                          : isPast ||
                                                                  isMondayOrFriday
                                                              ? Colors.black87
                                                              : Colors.black,
                                                  //  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 4),
                                          if (events.isNotEmpty)
                                            Column(
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    for (var i = 0;
                                                        i <
                                                            (events.length < 7
                                                                ? events.length
                                                                : 7);
                                                        i++)
                                                      Icon(
                                                        Icons.circle,
                                                        color: isPast
                                                            ? MainColor
                                                                .withOpacity(
                                                                    0.4)
                                                            : MainColor,
                                                        size: 7,
                                                      )
                                                  ],
                                                ),
                                                const SizedBox(height: 4.0),
                                                Text(
                                                  "(${events.length})",
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: isPast
                                                        ? null
                                                        : MainColor,
                                                  ),
                                                )
                                              ],
                                            )
                                          // AutoSizeText(
                                          //   "${events.length} ${(events.length == 1 ? "événement" : "événements").tr(context)}",
                                          //   maxLines: 1,
                                          //   style: TextStyle(
                                          //     color: isPast || isMondayOrFriday ? Colors.black87 : Colors.black,
                                          //     fontSize: 12,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                              minMonth: minMonth,
                              maxMonth: maxMonth,
                              initialMonth: _selectedDate,
                              cellAspectRatio: 1 / 1.3,
                              onPageChange: (date, pageIndex) {
                                setState(() {
                                  _selectedDate = date;
                                });
                              },
                              startDay: WeekDays.sunday,
                              headerStringBuilder: (DateTime date,
                                  {DateTime? secondaryDate}) {
                                DateFormat formatter = DateFormat(
                                    'MMMM yyyy',
                                    context
                                        .read<SelectedLangProvider>()
                                        .selectedLocale);
                                return FuncHelpers.capitalizeString(
                                    formatter.format(date));
                              },
                            );
                          } else {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                JumpingDots(
                                  color: MainColor,
                                  radius: 10,
                                  numberOfDots: 3,
                                  animationDuration:
                                      Duration(milliseconds: 200),
                                ),
                              ],
                            );
                          }
                        }),
                  ),
                  // Divider(color: MainColor, height: 0),
                ],
              ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1990),
      lastDate: DateTime(2050),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showErrorToast() {
    Fluttertoast.showToast(
      msg: "le personnel sélectionné n'est pas disponible ce jour-là"
          .tr(context, listen: false),
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  Widget _buildTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: MainColor, // Change the color to match your theme
      ),
    );
  }

  Salon? salonDropdownValue;
  Widget SalonDropdownwidget() {
    return Container(
      height: 45,
      // width: MediaQuery.of(context).size.width - 200,
      decoration: BoxDecoration(
        // color: Colors.grey[200], // Container background color
        color: Colors.white, // Container background color
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Salon>(
          hint: Text((" No Salon").tr(context)),
          padding: EdgeInsets.only(left: 5),
          value: salonDropdownValue,
          onChanged: (Salon? newValue) async {
            if (newValue != null) {
              salonDropdownValue = newValue;
              await GetServiceById(newValue.id.toString(), newValue.name);
              final service = allServices.isNotEmpty ? allServices.first : null;
              dropdownValue = service;
              if (service != null) {
                // await getStaffByServiceById(dropdownValue!.id);
                // await getStaffByServiceById(service.id);
                // if (staffDropdownValue == null) {
                //   await getStaffBySallonId(newValue.id);
                //   staffDropdownValue = allStaff.isNotEmpty ? allStaff.first : null;
                // }
                await getStaffBySallonId(newValue.id);
                staffDropdownValue =
                    allStaff.isNotEmpty ? allStaff.first : null;
                DevLogger.log(
                    "About to fetch with id ${service.id.toString()}");
                _fetchAndStoreBookingDetails(service.id.toString());
                getgreydays();
                setState(() {
                  dropdownValue = service;
                });
              } else {
                allStaff = [];
                staffDropdownValue = null;
              }
              final newListOfServices = allServices
                  .where((service) =>
                      service.salonID.toString() == newValue.id.toString())
                  .toList();
              DevLogger.log(allServices.toString());
              DevLogger.log(newListOfServices.toString());
              setState(() {});
              if (dropdownValue != null)
                _fetchAndStoreBookingDetails(dropdownValue!.id.toString());
              getgreydays();
            }
          },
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
          items: allsallons.map<DropdownMenuItem<Salon>>((Salon value) {
            return DropdownMenuItem<Salon>(
              value: value,
              child: Container(
                padding: EdgeInsets.symmetric(
                    vertical: 8.0, horizontal: 16.0), // Adjust padding
                child: Text(
                  value.name,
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

  StaffData? staffDropdownValue;
  Widget StaffDropdownwidget() {
    // DevLogger.log('All Staff: ${allStaff}');
    return Container(
      height: 45,
      // width: MediaQuery.of(context).size.width - 200,
      decoration: BoxDecoration(
        // color: Colors.grey[200], // Container background color
        color: Colors.white, // Container background color
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<StaffData>(
          hint: Text(("No Staff").tr(context)),
          padding: EdgeInsets.only(left: 5),
          value: staffDropdownValue,
          onChanged: (StaffData? newValue) {
            if (newValue != null) {
              setState(() {
                staffDropdownValue = newValue;
              });
              _fetchAndStoreBookingDetails(
                newValue['id'].toString(),
              );
              getgreydays();
            }
          },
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
          items: List<StaffData>.from(allStaff)
              .map<DropdownMenuItem<StaffData>>((StaffData value) {
            return DropdownMenuItem<StaffData>(
              value: value,
              child: Container(
                padding: EdgeInsets.symmetric(
                    vertical: 8.0, horizontal: 16.0), // Adjust padding
                child: Text(
                  "${value['name']}${Prefs.getUserRole().toLowerCase() == 'staff' ? " (Moi)".tr(context) : ''}",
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

  ServiceModel? dropdownValue;
  Widget Dropdownwidget() {
    return Container(
      height: 45,
      // width: MediaQuery.of(context).size.width - 200,
      decoration: BoxDecoration(
        // color: Colors.grey[200], // Container background color
        color: Colors.white, // Container background color
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ServiceModel>(
          hint: Text(("No Services").tr(context)),
          padding: EdgeInsets.only(left: 5),
          value: dropdownValue,
          onChanged: (ServiceModel? newValue) async {
            if (newValue != null) {
              // await getStaffByServiceById(newValue.id);

              //   await getStaffBySallonId(newValue.id);
              //   staffDropdownValue = allStaff.isNotEmpty ? allStaff.first : null;
              DevLogger.log("About to fetch with id ${newValue.id.toString()}");
              _fetchAndStoreBookingDetails(newValue.id.toString());
              getgreydays();
              setState(() {
                dropdownValue = newValue;
              });
            }
          },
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
          items: allServices
              .map<DropdownMenuItem<ServiceModel>>((ServiceModel value) {
            return DropdownMenuItem<ServiceModel>(
              value: value,
              child: Container(
                /* decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.white, // Divider color
                                width: 1.0, // Divider width
                              ),
                            ),
                          ),*/
                padding: EdgeInsets.symmetric(
                    vertical: 8.0, horizontal: 16.0), // Adjust padding
                child: Text(
                  value.title,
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

  GetServiceById(String id, String name) async {
    DevLogger.log("Salon id: $id");
    print("Salon id: $id");
    try {
      final response = await http.get(
        Uri.parse('$apiurl/api/getServiceBySalonId/${id}'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['services'] != null) {
          List<dynamic> services = List.from(data['services'])
              .where((service) => service['accepted'] == 1)
              .toList();

          if (Prefs.getUserRole().toLowerCase() == 'staff') {
            services = services.where((service) {
              final serviceStaff = service['staff_service'];
              bool isUserPresent = serviceStaff.any((staffService) {
                List<dynamic> staffList = staffService['staff'];
                return staffList.any((staff) =>
                    staff['name'].toString().toLowerCase() ==
                    Prefs.getUserName().toLowerCase());
              });
              return isUserPresent;
            }).toList();
            DevLogger.log("New services: ${services.toList()}");
          }

          List<ServiceModel> latestServices = services.map((service) {
            return ServiceModel.fromJson(service, id, name);
          }).toList();

          setState(() {
            allServices = latestServices;
          });

          print('Latest services 2: $latestServices');
        } else {
          print('Error: Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  Future<void> _fetchAndStoreBookingDetails(String id) async {
    DevLogger.log("Service id: $id");
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();

      final response = await http.post(
        Uri.parse('$apiurl/api/getBookingByServiceId'),
        body: {'service_id': id},
        headers: <String, String>{
          'Authorization': authToken,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);
        print("--------------------------------------");
        print(data['booking']);
        if (data['booking'] != null) {
          List<dynamic> salons = data['booking'];
          List<Reservation> latestPlaces = salons.map((booking) {
            String dateString = booking['created_at'];
            DateTime dateTime = DateTime.parse(dateString);

            String formattedDate =
                DateFormat('dd MMMM y', 'fr_FR').format(dateTime);

            return Reservation(
              id: booking['id'].toString(),
              folderNum: booking['folder_number'].toString(),
              price: booking['price']?.toString() ?? '0',
              emailStaff:
                  ((booking['user'] != null && booking['user'].isNotEmpty)
                          ? booking['user']
                          : booking['user_offline'])['email']
                      .toString(),
              reservationNumber:
                  ((booking['user'] != null && booking['user'].isNotEmpty)
                          ? booking['user']
                          : booking['user_offline'])['phone_number']
                      .toString(),
              phone_numberStaff:
                  ((booking['user'] != null && booking['user'].isNotEmpty)
                          ? booking['user']
                          : booking['user_offline'])['name']
                      .toString(),
              folder_number: "non used",
              nameStaff: booking['staff']['name'].toString(),
              start_at: booking['start_at'].toString().substring(0, 16),
              img: "$apiurl/storage/",
              adress: booking['at_address'].toString() == 'salon'
                  ? "Réservation au salon"
                  : "Réservation au client",
              name: "non used",
              bookingStatus: booking['booking_status'].toString(),
              date: booking['created_at'],
              description: booking['description'].toString(),
              starts_at: booking['start_at'].toString(),
              ends_at: booking['ends_at'].toString(),
              payment_status: booking['payment_status'].toString(),
            );
          }).toList();
          print('-------------------');
          print(latestPlaces);
          print('-------------------');
          latestPlaces = latestPlaces.reversed.toList();
          setState(() {
            placeses_filtred = latestPlaces;
            placeses = latestPlaces;
            _events = convertReservationsToCalendarEvents(latestPlaces);

            loading = false;
          });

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

  Set<String> daysSet = {};
  getgreydays() async {
    try {
      final response = await http
          .get(Uri.parse('$apiurl/api/getSalonById/${dropdownValue!.salonID}'));
      if (response.statusCode == 200) {
        // If the server returns a 200 OK response, parse the JSON
        List<dynamic> salonAvailabilityList =
            jsonDecode(response.body)['salon']['salon_availability'];

        // Convert the list of salon availability into a list of DaySchedule objects
        List<DayScheduleboom> daySchedules =
            salonAvailabilityList.map((availability) {
          return DayScheduleboom(
            id: availability['id'].toString(),
            day: availability['day'],
            startTime: TimeOfDay(
              hour: int.parse(availability['start_at'].split(":")[0]),
              minute: int.parse(availability['start_at'].split(":")[1]),
            ),
            endTime: TimeOfDay(
              hour: int.parse(availability['end_at'].split(":")[0]),
              minute: int.parse(availability['end_at'].split(":")[1]),
            ),
          );
        }).toList();
        setState(() {
          _salonData = removeDuplicateWeekdays(daySchedules);
        });
        daysSet =
            _salonData.map((schedule) => schedule.day.toLowerCase()).toSet();
      } else {
        // If the server returns an error response, throw an exception
        throw Exception('Failed to load data');
      }
    } catch (error) {
      // Handle any errors that might occur
      print('Error fetching data: $error');
    }
  }

  Future<List<DateTime>> getAvailableDays(int staffId, int serviceId) async {
    try {
      DevLogger.log({
        "staff_id": staffId.toString(),
        "service_id": serviceId.toString(),
      });
      final response = await http.post(
        Uri.parse('$apiurl/api/getDateFromStaff'),
        body: {
          "staff_id": staffId.toString(),
          "service_id": serviceId.toString(),
        },
      );
      // DevLogger.log("Availble dates " + response.body);
      if (response.statusCode == 200) {
        final List<dynamic> datesData =
            (jsonDecode(response.body)['date'] is List
                    ? jsonDecode(response.body)['date']
                    : jsonDecode(response.body)['date'].values)
                .map<String>((date) {
          final parts = date.split('-');
          return "20" + "${parts[0]}-${parts[1]}-${parts[2]}";
        }).toList();

        DevLogger.log("Availble dates " + datesData.toString());

        final List<DateTime> availalbleDatesForBooking =
            List.from(datesData.map((rawDate) {
          final int year = int.parse(rawDate.split('-')[0]);
          final int month = int.parse(rawDate.split('-')[1]);
          final int day = int.parse(rawDate.split('-')[2]);
          return DateTime(year, month, day);
        }).toList());

        DevLogger.log(availalbleDatesForBooking);
        return availalbleDatesForBooking;
      } else {
        return [];
      }
    } catch (error) {
      DevLogger.log('Error fetching data for available days: $error');
      return [];
    }
  }

  List<DayScheduleboom> removeDuplicateWeekdays(
      List<DayScheduleboom> daySchedules) {
    List<String> uniqueWeekdays = [];
    List<DayScheduleboom> uniqueSchedules = [];

    for (var schedule in daySchedules) {
      // Extract weekday from the schedule's day string
      String weekday = schedule.day;

      // Check if the weekday is already in the list of unique weekdays
      if (!uniqueWeekdays.contains(weekday)) {
        // Add the weekday to the list of unique weekdays
        uniqueWeekdays.add(weekday);
        // Add the corresponding schedule to the list of unique schedules
        uniqueSchedules.add(schedule);
      }
    }
    return uniqueSchedules;
  }

  List<CalendarEventData> convertReservationsToCalendarEvents(
      List<Reservation> reservations) {
    List<CalendarEventData> calendarEvents = [];

    for (Reservation reservation in reservations) {
      DateTime startTime = DateTime.parse(reservation.starts_at!);
      DateTime endTime = DateTime.parse(reservation
          .ends_at!); // startTime.add(Duration(hours: 1)); // Default duration
      String value = dropdownValue?.title ?? '';
      calendarEvents.add(
        CalendarEventData(
          date: startTime,
          title: reservation.nameStaff,
          description: value,
          startTime: startTime,
          endTime: endTime,
          event: reservation,
        ),
      );
    }

    return calendarEvents;
  }

  bool doesDateExist(DateTime date) {
    String formattedDate = formatWeekdayInFrench(date).toLowerCase();
    return !daysSet.contains(formattedDate);
  }

  String formatWeekdayInFrench(DateTime date) {
    var formatter = DateFormat('EEEE', 'fr_FR');
    return formatter.format(date);
  }

  List<sf.Appointment> convertToAppointments(DateTime selectedDate) {
    DevLogger.log(
        "All Events for ${selectedDate.toString()}: ${_events.toString()}");
    List<sf.Appointment> appointments = _events
        .where((eventData) =>
            eventData.date.year == selectedDate.year &&
            eventData.date.month == selectedDate.month &&
            eventData.date.day == selectedDate.day)
        .map((eventData) => sf.Appointment(
              startTime: eventData.startTime!,
              endTime: eventData.endTime!,
              subject: eventData.title,
              color:
                  Colors.green, // You may adjust this as per your requirements
            ))
        .toList();

    DevLogger.log("All Appointments: ${_events.toString()}");

    appointments.forEach((appointment) {
      DevLogger.log(appointment.startTime);
      DevLogger.log(appointment.endTime);
    });

    return appointments;
  }

  DayScheduleboom findDayScheduleboomByDayName(DateTime date) {
    String dayName = formatWeekdayInFrench(date);

    for (var daySchedule in _salonData) {
      if (daySchedule.day.toLowerCase() == dayName.toLowerCase()) {
        print("got you" + dayName);
        return daySchedule;
      }
    }

    return DayScheduleboom(
        day: date.toString(),
        endTime: TimeOfDay(hour: 0, minute: 0),
        startTime: TimeOfDay(hour: 0, minute: 0),
        id: '-1');
  }
}

class DayScheduleboom {
  final String day;
  final String id;
  TimeOfDay startTime;
  TimeOfDay endTime;

  DayScheduleboom({
    required this.id,
    required this.day,
    required this.startTime,
    required this.endTime,
  });
}
