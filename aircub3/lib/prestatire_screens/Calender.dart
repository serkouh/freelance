import 'dart:convert';

import 'package:aircub3/prestatire_screens/Drawer_prestatire.dart';
import 'package:aircub3/prestatire_screens/ListReservation.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:async';
import 'package:cell_calendar/cell_calendar.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;

import '../models/Client/prestation.dart';
import '../transition/drawer_tr.dart';
import 'package:http/http.dart' as http;

class Calender extends StatefulWidget {
  @override
  _CalenderState createState() => _CalenderState();
}

class _CalenderState extends State<Calender> {
  final cellCalendarPageController = CellCalendarPageController();

  List<String> daysOfWeek = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche'
  ];
  bool lundi = false;
  bool mardi = false;
  bool mercredi = false;
  bool jeudi = false;
  bool vendredi = false;
  bool samedi = false;
  bool dimanche = false;
  Map<String, bool> activeDaysMap = {
    'Lundi': false,
    'Mardi': false,
    'Mercredi': false,
    'Jeudi': false,
    'Vendredi': false,
    'Samedi': false,
    'Dimanche': false,
  };
  bool yourBoolValue = false;
////////////////////////////////////////////////////////////////////
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // Replace this with your actual data
  // List<CalendarEvent> events = [];
  late SharedPreferences _prefs;
  String selectedLanguage = '';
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

  Map<DateTime, List<Prestation>> allevents = {};
  Future<List<CalendarEvent>> getCalendar() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/gerer-calendrier';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    print(apiUrl);
    print(authToken);
    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      List<dynamic> responseData = jsonDecode(response.body);

      Map<DateTime, List<Prestation>> events_temp = {};

      for (var event in responseData) {
        DateTime startDate = DateTime.parse(event['start']);
        DateTime endDate = DateTime.parse(event['end']);

        for (var date = startDate;
            date.isBefore(endDate.add(Duration(days: 1)));
            date = date.add(Duration(days: 1))) {
          events_temp[date] ??= [];
          events_temp[date]!.add(
              Prestation.fromJson(event['prestation'], event['className']));
        }
      }
      allevents = events_temp;
      return convertToCalendarEvents(events_temp);
    } else {
      print('Error: ${response.statusCode} ${response.body}');
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(" ${response.body}"),
        onDismiss: () {},
      ).show(context);

      throw Exception('Failed to fetch events');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    //  getCalender();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        title: Text(
          translate('Calendrier', AllArabic, AllEnglish),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      drawer: PrestataireDrawer(currentPage: 2),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 10),
            SizedBox(height: 10),
            Container(
              height: 600,
              width: 400,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: FutureBuilder<List<CalendarEvent>>(
                  future: getCalendar(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text('Error: ${snapshot.error}'),
                      );
                    } else {
                      return CellCalendar(
                        cellCalendarPageController: cellCalendarPageController,
                        events: snapshot.data ?? [], // Use fetched events
                        daysOfTheWeekBuilder: (index) {
                          final labels = ["S", "M", "T", "W", "T", "F", "S"];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4.0),
                            child: Text(
                              labels[index],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                        monthYearLabelBuilder: (datetime) {
                          String formattedDate = DateFormat(
                                  'MMMM yyyy',
                                  selectedLanguage == 'Arabic'
                                      ? 'ar'
                                      : selectedLanguage == 'English'
                                          ? 'en'
                                          : 'fr')
                              .format(datetime ?? DateTime.now());

                          return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(children: [
                                const SizedBox(width: 16),
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.calendar_today,
                                      color: Color(0xFF005187)),
                                  onPressed: () async {
                                    final DateTime? pickedDate =
                                        await showDatePicker(
                                      locale: selectedLanguage == "English"
                                          ? Locale('en', '')
                                          : selectedLanguage == "Arabic"
                                              ? Locale('ar', '')
                                              : Locale("fr", 'FR'),
                                      context: context,
                                      initialDate: datetime ?? DateTime.now(),
                                      firstDate: DateTime(2022),
                                      lastDate: DateTime(2029),
                                    );
                                    if (pickedDate != null) {
                                      cellCalendarPageController.animateToDate(
                                        pickedDate,
                                        curve: Curves.linear,
                                        duration:
                                            const Duration(milliseconds: 300),
                                      );
                                    }
                                  },
                                )
                              ]));
                        },
                        onCellTapped: (date) {
                          print(date);
                          if (date != null) {
                            showDialog(
                              context: context,
                              builder: (_) => Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20.0),
                                ),
                                child: Container(
                                  padding: EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${translate("Tâches pour", AllArabic, AllEnglish)} ${DateFormat('dd/MM/yyyy').format(date)}:',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textDirection:
                                            selectedLanguage == "Arabic"
                                                ? ui.TextDirection.rtl
                                                : ui.TextDirection.ltr,
                                      ),
                                      SizedBox(height: 12),
                                      Divider(
                                        color: Color(0xFF005187),
                                        thickness: 1,
                                        height: 10,
                                      ),
                                      SizedBox(height: 12),
                                      Container(
                                        height: getEvenprestationForDate(
                                                    allevents[date], date)
                                                .length *
                                            35,
                                        child: SingleChildScrollView(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: getEvenprestationForDate(
                                                    allevents[date], date)
                                                .map((eventText) {
                                              print(eventText.adresse);
                                              return GestureDetector(
                                                  onTap: () {
                                                    Navigator.of(context).pop();

                                                    _showDetailsDialog(
                                                        context, eventText);
                                                  },
                                                  child: Padding(
                                                    padding: EdgeInsets.only(
                                                        bottom: 10),
                                                    child: Row(
                                                      children: [
                                                        Container(
                                                          height: 25,
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      10), // Adds 5 horizontal padding
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Color(
                                                                0xFF005187),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10), // Adds border radius
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: Colors
                                                                    .grey
                                                                    .withOpacity(
                                                                        0.2),
                                                                spreadRadius: 2,
                                                                blurRadius: 5,
                                                                offset: Offset(
                                                                    0,
                                                                    3), // changes position of shadow
                                                              ),
                                                            ],
                                                          ),
                                                          child: Center(
                                                            child: Text(
                                                              translate(
                                                                'Detail !',
                                                                AllArabic,
                                                                AllEnglish,
                                                              ),
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(width: 10),
                                                        Expanded(
                                                          child: Text(
                                                            eventText
                                                                .description,
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ));
                                            }).toList(),
                                          ),
                                        ),
                                      ),
                                      if (getEventTextsForDate(
                                              snapshot.data!, date)
                                          .isEmpty)
                                        Container(
                                            height: 50,
                                            child: Center(
                                              child: Text(
                                                translate(
                                                  'Aucune tâche pour cette journée',
                                                  AllArabic,
                                                  AllEnglish,
                                                ),
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            )),
                                      SizedBox(height: 24),
                                      Container(
                                        height: 30,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          //  color: Colors.yellow,
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(10)),
                                        ),
                                        child: ElevatedButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                          style: ElevatedButton.styleFrom(
                                            primary: Color(
                                                0xFF005187), // Change the primary color to blue
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                      top: Radius.circular(10)),
                                            ),
                                          ),
                                          child: Text(
                                            translate('Fermer', AllArabic,
                                                AllEnglish),
                                            style: TextStyle(
                                              color: Colors
                                                  .white, // Change text color to white for better visibility
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (getEventTextsForDate(
                                              snapshot.data!, date)
                                          .isNotEmpty)
                                        Container(
                                          height: 30,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            //   color: Colors.yellow,
                                            borderRadius: BorderRadius.vertical(
                                                bottom: Radius.circular(10)),
                                          ),
                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        ListReservation()),
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              primary: Color(
                                                  0xFF005187), // Change the primary color to blue
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.vertical(
                                                        bottom: Radius.circular(
                                                            10)),
                                              ),
                                            ),
                                            child: Text(
                                              translate('Voir tout', AllArabic,
                                                  AllEnglish),
                                              style: TextStyle(
                                                color: Colors
                                                    .white, // Change text color to white for better visibility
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
                        },
                        onPageChanged: (firstDate, lastDate) {
                          /// Called when the page was changed
                          /// Fetch additional events by using the range between [firstDate] and [lastDate] if you want
                        },
                      );
                    }
                  },
                ),
              ),
            ),

            /*   TableCalendar(
              firstDay: DateTime.utc(2022, 1, 1),
              lastDay: DateTime.utc(2029, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              availableCalendarFormats: {
                CalendarFormat.month: 'Month',
              },
              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              eventLoader: (DateTime day) {
                List<List<dynamic>> s = getEventsForDate(events, day);
                print(s.length);
                return s;
              },
              locale: selectedLanguage == "English"
                  ? 'en'
                  : selectedLanguage == "Arabic"
                      ? 'ar'
                      : "fr",
            ),
            SizedBox(height: 20),
            SizedBox(height: 20),
            if (_selectedDay != null)
              Column(
                children: [
                  if (getEventsStringsForDate(events, _selectedDay!).isNotEmpty)
                    Text(
                      '${translate("tâches pour", AllArabic, AllEnglish)} ${_selectedDay!.day}/${_selectedDay!.month}/${_selectedDay!.year}:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  hello(),
                  SizedBox(height: 10),
                  if (getEventsStringsForDate(events, _selectedDay!).isEmpty)
                    Container(
                        height: 300,
                        child: Center(
                          child: Text(translate(
                              'Aucune tâche pour cette journée',
                              AllArabic,
                              AllEnglish)),
                        )),
                ],
              ),*/
            SizedBox(height: 30),
            /* Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                child: Divider(
                  thickness: 1,
                  color: Color(0xFF005187),
                ),
              ),
            ),*/
          ],
        ),
      ),
    );
  }

  hello(DateTime date, List<CalendarEvent>? events) {
    if (events != null) {
      if (getEventTextsForDate(events, date).isNotEmpty) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: getEventTextsForDate(events, date)
              .map((eventString) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: eventString
                        .split(', ')
                        .map((te) => Container(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    // _showDetailsDialog(context);
                                  },
                                  icon: Icon(Icons.info,
                                      color: Color(0xFF005187), size: 16),
                                ),
                                Text(te),
                              ],
                            )))
                        .toList(),
                  ))
              .toList(),
        );
      } else {
        return Container(); // Return an empty container or handle the case when there are no events.
      }
    } else {
      return Container(); // Return an empty container or handle the case when there are no events.
    }
  }

  Widget _buildDayCheckbox(String day) {
    return Expanded(
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: activeDaysMap[day]! ? Color(0xFF005187) : Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.all(5),
        child: InkWell(
          onTap: () {
            setState(() {
              activeDaysMap[day] = !activeDaysMap[day]!;
            });
          },
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                fontSize: 16,
                color: activeDaysMap[day]! ? Colors.white : Colors.black,
                fontWeight:
                    activeDaysMap[day]! ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<List<dynamic>> getEventsForDate(
      Map<DateTime, List<dynamic>> events, DateTime targetDate) {
    List<List<dynamic>> result = [];

    events.forEach((eventDate, tasks) {
      if (eventDate.toString().substring(0, 10) ==
          targetDate.toString().substring(0, 10)) {
        for (String tsk in tasks) {
          result.add(tasks);
        }
      }
    });
    return result;
  }

  List<String> getEventTextsForDate(
      List<CalendarEvent> events, DateTime selectedDate) {
    List<String> eventTexts = [];
    for (var event in events) {
      if (event.eventDate.year == selectedDate.year &&
          event.eventDate.month == selectedDate.month &&
          event.eventDate.day == selectedDate.day) {
        eventTexts.add(event.eventName);
      }
    }
    return eventTexts;
  }

  List<Prestation> getEvenprestationForDate(
      List<Prestation>? events, DateTime selectedDate) {
    List<Prestation> eventTexts = [];
    if (events == null) {
      return [];
    }
    for (var event in events) {
      if (event.date.toString().substring(0, 10) ==
          selectedDate.toString().substring(0, 10)) {
        eventTexts.add(event);
      }
    }
    return eventTexts;
  }

  List<CalendarEvent> convertToCalendarEvents(
      Map<DateTime, List<Prestation>> events) {
    final List<CalendarEvent> convertedEvents = [];

    final eventTextStyle = TextStyle(
      fontSize: 9,
      color: Colors.white,
    );
    print(events);
    events.forEach((date, eventList) {
      eventList.forEach((eventName) {
        convertedEvents.add(
          CalendarEvent(
            eventTextStyle: TextStyle(color: Colors.white),
            eventName: eventName.title,
            eventDate: date,
            eventBackgroundColor:
                _getEventBackgroundColor(eventName.type ?? ''),
          ),
        );
      });
    });
    print("bbbbbbbbbbbbbbbbbbbbbb" + convertedEvents.toString());
    return convertedEvents;
  }

  Color _getEventBackgroundColor(String eventName) {
    if (eventName.toLowerCase().contains('bg-success')) {
      return Colors.green;
    } else if (eventName.toLowerCase().contains('bg-dark')) {
      return Colors.grey;
    }
    return Colors.deepOrange;
  }

  void _showDetailsDialog2(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          /*title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 20,
              ),
              Text(
                translate('Prestation Details', AllArabic, AllEnglish),
                style: TextStyle(color: Color(0xFF005187), fontSize: 16),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),*/
          content: Container(
              height: MediaQuery.of(context).size.height * 0.8,
              width: MediaQuery.of(context).size.width * 0.8,
              child: DefaultTabController(
                length: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TabBar(
                      tabs: [
                        Tab(
                          child: Text(
                            translate('Prestation', AllArabic, AllEnglish),
                            style: TextStyle(color: Color(0xFF005187)),
                          ),
                        ),
                        Tab(
                          child: Text(
                            translate('Client', AllArabic, AllEnglish),
                            style: TextStyle(color: Color(0xFF005187)),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10),
                    Expanded(
                      child: TabBarView(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDetailRow(
                                Icons.article_outlined,
                                translate('Titre', AllArabic, AllEnglish),
                                " prestation.title",
                              ),
                              Divider(),
                              _buildDetailRow(
                                Icons.description_outlined,
                                translate('Description', AllArabic, AllEnglish),
                                " prestation.description",
                              ),
                              Divider(),
                              _buildDetailRow(
                                Icons.location_city_outlined,
                                translate('Ville', AllArabic, AllEnglish),
                                "prestation.city",
                              ),
                              Divider(),
                              _buildDetailRow(
                                Icons.location_on_outlined,
                                translate('Adresse', AllArabic, AllEnglish),
                                " prestation.address",
                              ),
                              Divider(),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDetailRow(
                                Icons.category_outlined,
                                translate('Catégories', AllArabic, AllEnglish),
                                "prestation.type",
                              ),
                              Divider(),
                              _buildDetailRow(
                                Icons.local_fire_department_outlined,
                                translate('Spécialité', AllArabic, AllEnglish),
                                "prestation.spec",
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                        height:
                            10), // Add spacing between the TabView and buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            // Add functionality for Proceed button
                          },
                          child: Text('Proceed'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop(); // Close the dialog
                          },
                          child: Text('Close'),
                        ),
                      ],
                    ),
                  ],
                ),
              )),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Color(0xFF005187), size: 16),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                SizedBox(height: 2),
                Text(
                  value.toString(),
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailsDialog(BuildContext context, Prestation prestation) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 20,
              ),
              Text(
                translate('Prestation Details', AllArabic, AllEnglish),
                style: TextStyle(color: Color(0xFF005187), fontSize: 16),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(Icons.article_outlined,
                  translate('Titre', AllArabic, AllEnglish), prestation.title),
              Divider(),
              _buildDetailRow(
                  Icons.description_outlined,
                  translate('Description', AllArabic, AllEnglish),
                  prestation.description),
              Divider(),
              _buildDetailRow(
                  Icons.location_city_outlined,
                  translate('Référence', AllArabic, AllEnglish),
                  prestation.reference),
              Divider(),
              _buildDetailRow(
                  Icons.location_on_outlined,
                  translate('Adresse', AllArabic, AllEnglish),
                  prestation.adresse),
              Divider(),
              _buildDetailRow(
                  Icons.category_outlined,
                  translate('Temps', AllArabic, AllEnglish),
                  prestation.hour + " h"),
              Divider(),
              _buildDetailRow(
                  Icons.local_fire_department_outlined,
                  translate('Date', AllArabic, AllEnglish),
                  prestation.date.substring(0, 10)),
              Divider(),
              _buildDetailRow(
                  Icons.local_fire_department_outlined,
                  translate('Date', AllArabic, AllEnglish),
                  prestation.date.substring(0, 10)),
              SizedBox(
                  height: 10), // Add spacing between the TabView and buttons
              if (prestation.type.toString().contains('bg-dark'))
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        checkDialog(prestation.id.toString(), "Confirmée");
                      },
                      icon: Icon(Icons.check),
                      label: Text(
                        translate('Accepter', AllArabic, AllEnglish),
                      ),
                      style: ElevatedButton.styleFrom(
                        primary: Colors.green, // Change button color to green
                        padding: EdgeInsets.symmetric(
                            vertical: 4, horizontal: 10), // Increase padding
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        cancelDialog(prestation.id.toString());
                      },
                      icon: Icon(Icons.close),
                      label: Text(
                        translate('Refuser', AllArabic, AllEnglish),
                      ),
                      style: ElevatedButton.styleFrom(
                        primary: Colors.red, // Change button color to red
                        padding: EdgeInsets.symmetric(
                            vertical: 4, horizontal: 10), // Increase padding
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  checkDialog(String id, String status) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0), // Add border radius
          ),
          title: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Image.asset(
                  'assets/icons8-confirm-48.png', // Add image in the title
                  width: 30,
                  height: 30,
                ),
              ),
              Text(
                translate("Confirmation", AllArabic, AllEnglish),
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Container(
            height: 100,
            child: Column(
              children: [
                Text(
                  translate("Confirmez que vous avez traité cette réservation",
                      AllArabic, AllEnglish),
                ),
                SizedBox(
                  height: 15,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      icon: Icon(Icons.cancel,
                          color: Colors.red), // Add icon to Cancel button
                      label: Text(translate("Annuler", AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.red)),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        if (status == "Confirmée") {
                          validate(id);
                        } else {}
                      },
                      icon: Icon(Icons.check_circle,
                          color: Colors.green), // Add icon to Confirm button
                      label: Text(translate("Comfirmer", AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.green)),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  cancelDialog(String id) {
    TextEditingController _textFieldController =
        TextEditingController(); // Add text editing controller

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(20.0), // Ajouter un rayon de bordure
          ),
          title: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Image.asset(
                  'assets/Basic_Ui_1250-removebg-preview.png', // Ajouter une image dans le titre
                  width: 30,
                  height: 30,
                ),
              ),
              Text(
                translate("Annulation", AllArabic, AllEnglish),
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Container(
            //  height: 175,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  translate(
                      "Confirmez-vous l'annulation de cette réservation ?",
                      AllArabic,
                      AllEnglish),
                ), // Update the content message
                SizedBox(
                  height: 15,
                ),
                TextField(
                  maxLines: 3,
                  minLines: 1,
                  controller: _textFieldController,
                  decoration: InputDecoration(
                    hintText: translate("Pourquoi refusez-vous ?", AllArabic,
                        AllEnglish), // Add hint text
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context)
                            .pop(); // Fermer la boîte de dialogue
                      },
                      icon: Icon(Icons.cancel,
                          color: Colors
                              .red), // Ajouter une icône au bouton Annuler
                      label: Text(translate("Annuler", AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.red)),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        refuse(id, _textFieldController.text);
                      },
                      icon: Icon(Icons.check_circle,
                          color: Colors
                              .green), // Ajouter une icône au bouton Confirmer
                      label: Text(translate("Comfirmer", AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.green)),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  validate(String id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();
      final response = await http.post(
        Uri.parse(
            'https://app.aircub.ma/api/prestataire/validate-reservation/${id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken
        },
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Bien accepte'),
          onDismiss: () {},
        ).show(context);
        setState(() {});
      } else {
        print('Error 9: ${response.statusCode}');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(" ${response.body}"),
          onDismiss: () {},
        ).show(context);
      }
    } catch (error) {
      print('Error 8: $error');
    }
  }

  refuse(String id, String comment) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();
      final response = await http.post(
          Uri.parse(
              'https://app.aircub.ma/api/prestataire/refuse-reservation/${id}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': authToken
          },
          body: jsonEncode({"comment": comment}));
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Bien refuser'),
          onDismiss: () {},
        ).show(context);
        setState(() {});
      } else {
        print('Error 9: ${response.statusCode}');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(" ${response.body}"),
          onDismiss: () {},
        ).show(context);
      }
    } catch (error) {
      print('Error 8: $error');
    }
  }
}

class Event {
  final String type;
  final String name;

  Event({
    required this.type,
    required this.name,
  });
}
