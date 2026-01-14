import 'dart:convert';

import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:spabuisiness/Screens/Dashboard/bottomNav.dart';
import 'package:spabuisiness/Screens/Reservations/List_reservations.dart';
import 'package:spabuisiness/Screens/Reservations/oneday.dart';
import 'package:spabuisiness/Screens/Salons/SalonClass.dart';
import 'package:spabuisiness/Screens/Services/serviceModel.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:http/http.dart' as http;
import 'package:syncfusion_flutter_calendar/calendar.dart' as sf;
import '../Logins/drawer.dart';
import 'package:intl/intl.dart';

DateTime get _now => DateTime.now();

class Calender extends StatefulWidget {
  @override
  _CalenderState createState() => _CalenderState();
}

class _CalenderState extends State<Calender> {
  List<DayScheduleboom> _salonData = [];
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  DateTime _selectedDate = DateTime.now();
  EventController event_controller = EventController();
  List<Reservation> placeses = [];
  List<Reservation> placeses_filtred = [];
  bool loading = false;
  List<CalendarEventData> _events = [];

  fetchalll() async {
    _prefs = await SharedPreferences.getInstance();

    allsallons = await fetchSalons(
        int.parse(_prefs.getString('id').toString()), 'spaOwner');
    if (allsallons.isNotEmpty) {
      for (var sallon in allsallons) {
        await GetServiceById(sallon.id.toString(), sallon.name);
      }
    }

    setState(() {
      dropdownValue = items[0];
    });
    _fetchAndStoreBookingDetails(
      dropdownValue!.id.toString(),
    );
    getgreydays();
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

  Future _loadLanguage() async {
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
    fetchalll();
  }

  @override
  Widget build(BuildContext context) {
    DateTime minMonth = DateTime(DateTime.now().year, DateTime.now().month);
    DateTime maxMonth = DateTime(DateTime.now().year, DateTime.now().month + 6);
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text('Calendrier 2'),
        actions: [NavBar()],
      ),
      drawer: CustomDrawer(
        currentPage: 4,
      ),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.95,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 25,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: 15),
                    _buildTitle(translate('Filtrer par service')),
                    SizedBox(width: 15),
                    Dropdownwidget(),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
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
                  width: double.infinity,
                  height: 45 * 7 * 1.3,
                  child: MonthView(
                    controller: EventController()..addAll(_events),
                    headerStyle: HeaderStyle(),
                    showBorder: false,
                    cellBuilder: (date, events, isToday, isInMonth, value) {
                      bool isPast = date.isBefore(DateTime.now());
                      bool isMondayOrFriday = doesDateExist(date);

                      return GestureDetector(
                        onTap: () {
                          if (!isPast && !isMondayOrFriday) {
                            print(convertToAppointments(date));
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                String id = '0';
                                if (dropdownValue != null) {
                                  id = dropdownValue!.id.toString();
                                }
                                print("salon id : " +
                                    dropdownValue!.salonID.toString());
                                return DayScheduleDialog(
                                  staff: dropdownValue!,
                                  date: date,
                                  scedule: findDayScheduleboomByDayName(date),
                                  appointments: convertToAppointments(date),
                                );
                              },
                            );
                          } else {
                            _showErrorToast();
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isPast || isMondayOrFriday
                                ? Colors.grey[300]
                                : events.isNotEmpty
                                    ? Colors.green[300]
                                    : Colors.green[20],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Container(
                                height: 30,
                                child: Center(
                                  child: Text(
                                    "${date.day}",
                                    style: TextStyle(
                                      color: isPast || isMondayOrFriday
                                          ? Colors.black87
                                          : Colors.black,
                                      //  fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 4),
                              if (events.isNotEmpty)
                                AutoSizeText(
                                  "${events.length} events",
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: isPast || isMondayOrFriday
                                        ? Colors.black87
                                        : Colors.black,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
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
                    headerBuilder: MonthHeader.hidden,
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Center(
                    child: Container(
                  width: 200,
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MainColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "${_selectedDate.month}/${_selectedDate.year}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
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
      msg: "Vous ne pouvez pas sélectionner des jours passés ou désactivés.",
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

  List<Salon> allsallons = [];

  ServiceModel? dropdownValue;
  Widget Dropdownwidget() {
    return Container(
      height: 45,
      width: MediaQuery.of(context).size.width - 200,
      decoration: BoxDecoration(
        color: Colors.grey[200], // Container background color
        borderRadius: BorderRadius.circular(10.0),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ServiceModel>(
          hint: Text(translate("Services")),
          value: dropdownValue,
          onChanged: (ServiceModel? newValue) {
            if (newValue != null) {
              setState(() {
                dropdownValue = newValue;
              });
              _fetchAndStoreBookingDetails(
                newValue.id.toString(),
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
          items:
              items.map<DropdownMenuItem<ServiceModel>>((ServiceModel value) {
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

  List<ServiceModel> items = [];

  GetServiceById(String id, String name) async {
    try {
      final response = await http.get(
        Uri.parse('$apiurl/api/getServiceBySalonId/${id}'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['services'] != null) {
          List<dynamic> services = data['services'];

          List<ServiceModel> latestServices = services.map((service) {
            return ServiceModel.fromJson(service, id, name);
          }).toList();

          setState(() {
            items.addAll(latestServices);
          });

          print('Latest services: $latestServices');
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

        if (data['booking'] != null) {
          List<dynamic> salons = data['booking'];
          List<Reservation> latestPlaces = salons.map((booking) {
            String dateString = booking['created_at'];
            DateTime dateTime = DateTime.parse(dateString);

            String formattedDate =
                DateFormat('dd MMMM y', 'fr_FR').format(dateTime);
            return Reservation(
              id: booking['id'].toString(),
              emailStaff: booking['user_offline']['email'].toString(),
              reservationNumber:
                  booking['user_offline']['phone_number'].toString(),
              phone_numberStaff: booking['user_offline']['name'].toString(),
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
              price: '0',
              payment_status: booking['payment_status'].toString(),
            );
          }).toList();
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
      DateTime startTime = DateTime.parse(reservation.start_at);
      DateTime endTime = startTime.add(Duration(hours: 1)); // Default duration
      String value = dropdownValue != null ? dropdownValue!.title : '';
      calendarEvents.add(CalendarEventData(
          date: startTime,
          title: reservation.nameStaff,
          description: value,
          startTime: startTime,
          endTime: endTime,
          event: reservation));
    }

    return calendarEvents;
  }

  bool doesDateExist(DateTime date) {
    print("wee");
    String formattedDate = formatWeekdayInFrench(date).toLowerCase();
    return !daysSet.contains(formattedDate);
  }

  String formatWeekdayInFrench(DateTime date) {
    var formatter = DateFormat('EEEE', 'fr_FR');
    return formatter.format(date);
  }

  List<sf.Appointment> convertToAppointments(DateTime selectedDate) {
    List<sf.Appointment> appointments = [];
    print("i m converting data ");
    for (var eventData in _events) {
      if (eventData.date.year == selectedDate.year &&
          eventData.date.month == selectedDate.month &&
          eventData.date.day == selectedDate.day) {
        appointments.add(
          sf.Appointment(
            startTime: eventData.startTime!,
            endTime: eventData.endTime!,
            subject: eventData.title,
            color: Colors.green, // You may adjust this as per your requirements
          ),
        );
        print(eventData.startTime!);
        print(
          eventData.endTime!,
        );
      }
    }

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
