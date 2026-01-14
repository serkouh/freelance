import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_user_guildance/flutter_user_guildance.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';

import '../../../../../translation/drawer_tr.dart';

class edit_salon_availability extends StatefulWidget {
  final String IDsalon;
  final String salonname;
  final String newsalon;
  final VoidCallback onNext;

  const edit_salon_availability(
      {Key? key,
      required this.onNext,
      required this.IDsalon,
      required this.newsalon,
      required this.salonname})
      : super(key: key);
  @override
  _edit_salon_availabilityState createState() =>
      _edit_salon_availabilityState();
}

class _edit_salon_availabilityState extends State<edit_salon_availability> {
  List<DaySchedule> _daySchedules = [];
  List<DaySchedule> _salonData = [];
  final player = AudioPlayer();
  // late SharedPreferences _prefs;
  String selectedLanguage = '';
  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

  //     ;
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
  bool active = true;
  @override
  void initState() {
    super.initState();
    // _loadLanguage();

    print("the id is " + widget.IDsalon);
    // ignore: unused_local_variable
    List<String> daysOfWeek = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche'
    ];
    processStaffAvailability(daysOfWeek);
  }

  List<String> newdays = [];

  void processStaffAvailability(List<String> _daysOfWeek) async {
    await fetchData();
    List<DaySchedule> updatedSchedules = [];

    // Loop through _daysOfWeek to ensure all days are covered
    for (var day in _daysOfWeek) {
      if (_salonData.any((schedule) => schedule.day == day)) {
        // If availability information is available for the day, update _daySchedules
        var salonSchedule =
            _salonData.firstWhere((schedule) => schedule.day == day);
        updatedSchedules.add(DaySchedule(
          id: salonSchedule.id,
          day: day,
          startTime: salonSchedule.startTime,
          endTime: salonSchedule.endTime,
        ));
      } else {
        newdays.add(day);
        updatedSchedules.add(DaySchedule(
          id: '-1',
          day: day,
          startTime: TimeOfDay(hour: 0, minute: 0),
          endTime: TimeOfDay(hour: 0, minute: 0),
        ));
      }
    }

    // Update the state with the updated schedules
    setState(() {
      _daySchedules = updatedSchedules;
    });
    _checkAndShowGuidance();
    // Return an empty list if there is an error
  }

  Future<void> _checkAndShowGuidance() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasShownGuidance = prefs.getBool('hasShownGuidance2') ?? false;

    if (!hasShownGuidance) {
      // Show the guidance
      userGuidanceController.show(group: 1);

      // Set the flag to true so it won't show again
      await prefs.setBool('hasShownGuidance2', true);
    }
  }

  Future<void> fetchData() async {
    try {
      final response = await http
          .get(Uri.parse('$apiurl/api/getSalonById/${widget.IDsalon}'));
      if (response.statusCode == 200) {
        // If the server returns a 200 OK response, parse the JSON
        List<dynamic> salonAvailabilityList =
            jsonDecode(response.body)['salon']['salon_availability'];

        // Convert the list of salon availability into a list of DaySchedule objects
        List<DaySchedule> daySchedules =
            salonAvailabilityList.map((availability) {
          return DaySchedule(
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
        print("////////////////////////////////////////////////////");
        print(daySchedules);
        print("////////////////////////////////////////////////////");

        setState(() {
          _salonData = daySchedules;
        });
      } else {
        // If the server returns an error response, throw an exception
        throw Exception('Failed to load data');
      }
    } catch (error) {
      // Handle any errors that might occur
      print('Error fetching data: $error');
    }
  }

  bool dayExistsInSalonData(String day) {
    // Convert day to lowercase for case-insensitive comparison
    String lowerCaseDay = day.toLowerCase();

    // Check if _salonData is not empty and not null
    if (_salonData.isNotEmpty) {
      // Check if any DaySchedule in _salonData has the given day
      return _salonData
          .any((schedule) => schedule.day.toLowerCase() == lowerCaseDay);
    } else {
      return false;
    }
  }

  final UserGuidanceController userGuidanceController =
      UserGuidanceController();

  @override
  Widget build(BuildContext context) {
    return UserGuidance(
        controller: userGuidanceController,
        opacity: 0.5,
        child: Scaffold(
            body: UserGuildanceAnchor(
          step: 1,
          group: 1,
          tag:
              "Sélectionnez les jours et les heures pendant lesquels votre salon sera disponible pour offrir des services",
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  widget.salonname,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: MainColor,
                    fontSize: 20,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _daySchedules.length,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 4,
                      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        title: Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text(
                            (_daySchedules[index].day),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        subtitle: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                _showTimePicker(context, index, true);
                              },
                              child: Text(
                                '${("Début")} : ${_formatTime(_daySchedules[index].startTime)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _daySchedules[index].startTime.hour ==
                                              0 &&
                                          _daySchedules[index]
                                                  .startTime
                                                  .minute ==
                                              0
                                      ? Colors
                                          .grey // Change color to grey if time is 00:00
                                      : MainColor,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                    color: _daySchedules[index]
                                                    .startTime
                                                    .hour ==
                                                0 &&
                                            _daySchedules[index]
                                                    .startTime
                                                    .minute ==
                                                0
                                        ? Colors
                                            .grey // Change color to grey if time is 00:00
                                        : MainColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 20,
                            ),
                            OutlinedButton(
                              onPressed: () {
                                _showTimePicker(context, index, false);
                              },
                              child: Text(
                                '${("Fin")} : ${_formatTime(_daySchedules[index].endTime)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _daySchedules[index].endTime.hour ==
                                              0 &&
                                          _daySchedules[index].endTime.minute ==
                                              0
                                      ? Colors
                                          .grey // Change border color to grey if time is 00:00
                                      : MainColor,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                    color: _daySchedules[index].endTime.hour ==
                                                0 &&
                                            _daySchedules[index]
                                                    .endTime
                                                    .minute ==
                                                0
                                        ? Colors
                                            .grey // Change border color to grey if time is 00:00
                                        : MainColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.copy),
                          onPressed: () {
                            _showCopyDialog(context, index);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly, // Adjust as needed
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all<Color>(
                            (verify() && active) ? MainColor : Colors.grey),
                      ),
                      onPressed: () {
                        if (active) {
                          updateStaffAvailability();
                        }
                      },
                      child: Text(('Enregistrer')),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all<Color>(
                            (verify() && active) ? MainColor : Colors.grey),
                      ),
                      onPressed: () async {
                        if (active) {
                          if (verify()) {
                            await updateStaffAvailability();
                            widget.onNext();
                          } else {
                            ElegantNotification.error(
                              animationDuration:
                                  const Duration(milliseconds: 600),
                              width: 360,
                              position: Alignment.bottomCenter,
                              animation: AnimationType.fromBottom,
                              title: const Text('Erreur'),
                              description: Text(
                                  'Veuillez sélectionner au moins un jour.'),
                              onDismiss: () {},
                            ).show(context);
                          }
                        }
                      },
                      child: Text(('Suivant')),
                    ),
                  ),
                ],
              )
            ],
          ),
        )));
  }

  Future<void> _showTimePicker(
      BuildContext context, int index, bool isStartTime) async {
    TimeOfDay selectedTime = isStartTime
        ? _daySchedules[index].startTime
        : _daySchedules[index].endTime;

    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedTime) {
      // Check if the selected time is within the salon's availability range for the day
      if (isStartTime) {
        if (true) {
          print(_daySchedules[index].startTime);
          setState(() {
            _daySchedules[index].startTime = picked;
          });
          // ignore: dead_code
        } else {
          // Show error dialog with error message and available hours
          showErrorDialog(
            context,
            "L'heure de ${("Début")} sélectionnée est en dehors de la plage horaire de disponibilité du salon pour ${(_daySchedules[index].day)}",
            _salonData,
          );
        }
      } else {
        if (true) {
          if (_daySchedules[index].startTime.hour < picked.hour ||
              (_daySchedules[index].startTime.hour == picked.hour &&
                  _daySchedules[index].startTime.minute <= picked.minute)) {
            setState(() {
              _daySchedules[index].endTime = picked;
            });
          } else {
            // Show error dialog with error message
            showErrorDialog(
              context,
              "L'heure de fin sélectionnée doit être postérieure à l'heure de ${("Début")} pour ${(_daySchedules[index].day)}",
              [],
            );
          }
          // ignore: dead_code
        } else {
          // Show error dialog with error message and available hours
          showErrorDialog(
            context,
            "L'heure de fin sélectionnée est en dehors de la plage horaire de disponibilité du salon pour ${(_daySchedules[index].day)}",
            _salonData,
          );
        }
      }
    }
  }

  bool _isWithinSalonAvailabilityRange(
      int index, TimeOfDay startTime, TimeOfDay endTime) {
    // Check if _salonData is not empty and not null
    if (_salonData.isNotEmpty) {
      // Find the availability entry for the selected day
      DaySchedule dayAvailability = _salonData.firstWhere(
        (availability) =>
            availability.day.toLowerCase() ==
            (_daySchedules[index].day).toLowerCase(),
        orElse: () => DaySchedule(
          id: '-1',
          day: '', // Provide default values
          startTime: TimeOfDay(hour: 0, minute: 0),
          endTime: TimeOfDay(hour: 0, minute: 0),
        ),
      );

      // Extract the start and end times from the availability entry
      var startAt = dayAvailability.startTime;
      var endAt = dayAvailability.endTime;

      // Check if the selected time falls within the availability range
      return (startTime.hour > startAt.hour ||
              (startTime.hour == startAt.hour &&
                  startTime.minute >= startAt.minute)) &&
          (endTime.hour < endAt.hour ||
              (endTime.hour == endAt.hour && endTime.minute <= endAt.minute));
    } else {
      return false;
    }
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _showCopyDialog(BuildContext context, int index) async {
    int selectedDayIndex = 0;
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(('Copier à partir de quel jour ?')),
          content: DropdownButton<int>(
            value: selectedDayIndex,
            onChanged: (int? newIndex) {
              setState(() {
                selectedDayIndex = newIndex!;
              });
            },
            items: List.generate(
              _daySchedules.length,
              (index) => DropdownMenuItem<int>(
                value: index,
                child: Text((_daySchedules[index].day)),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(('Annuler')),
            ),
            ElevatedButton(
              onPressed: () {
                _copySchedule(selectedDayIndex, index);
                Navigator.of(context).pop();
              },
              child: Text(('Confirmer')),
            ),
          ],
        );
      },
    );
  }

  void _copySchedule(int sourceIndex, int destinationIndex) {
    setState(() {
      _daySchedules[destinationIndex].startTime =
          _daySchedules[sourceIndex].startTime;
      _daySchedules[destinationIndex].endTime =
          _daySchedules[sourceIndex].endTime;
    });
  }

// Function to show error dialog
  void showErrorDialog(
    BuildContext context,
    String errorMessage,
    List<DaySchedule> availableHours,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0), // Set border radius here
          ),
          title: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red,
              ),
              SizedBox(width: 8),
              Text(
                'Error',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  errorMessage,
                  style: TextStyle(color: Colors.black),
                ),
              ),
              SizedBox(height: 16), // Add spacing between paragraphs
              Text(
                availableHours.isNotEmpty ? ('Heures disponibles : ') : '',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              for (var schedule in availableHours)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(Icons.access_time, color: MainColor),
                      SizedBox(width: 8),
                      Text(
                        '${schedule.day}: ${_formatTime(schedule.startTime)} - ${_formatTime(schedule.endTime)}',
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(('OK')),
            ),
          ],
        );
      },
    );
  }

  verify() {
    for (var daySchedule in _daySchedules) {
      if (daySchedule.startTime != TimeOfDay(hour: 0, minute: 0) &&
          daySchedule.endTime != TimeOfDay(hour: 0, minute: 0)) {
        return true;
      }
    }
    return false;
  }

  Future<void> updateStaffAvailability() async {
    setState(() {
      active = false;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    for (var daySchedule in _daySchedules) {
      if (daySchedule.startTime != TimeOfDay(hour: 0, minute: 0) &&
          daySchedule.endTime != TimeOfDay(hour: 0, minute: 0)) {
        final startTimeFormatted =
            '${daySchedule.startTime.hour.toString().padLeft(2, '0')}:${daySchedule.startTime.minute.toString().padLeft(2, '0')}';
        final endTimeFormatted =
            '${daySchedule.endTime.hour.toString().padLeft(2, '0')}:${daySchedule.endTime.minute.toString().padLeft(2, '0')}';

        String api = daySchedule.id == "-1"
            ? "storeSalonAvailability"
            : "updateSalonAvailability";
        String requestBody = '';
        if (daySchedule.id == "-1") {
          requestBody = jsonEncode({
            "day": daySchedule.day,
            "start_at": startTimeFormatted,
            "end_at": endTimeFormatted,
            "description": "Morning shift",
            "salon_id": widget.IDsalon,
          });
        } else {
          requestBody = jsonEncode({
            "day": daySchedule.day,
            "start_at": startTimeFormatted,
            "end_at": endTimeFormatted,
            "description": "Morning shift",
            "salon_availibility_id": daySchedule.id,
          });
        }

        print('Request Body: $requestBody');
        try {
          // Make the API call
          final response = await http.post(
            Uri.parse('$apiurl/api/$api'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
              'Authorization': authToken,
            },
            body: requestBody,
          );
          print(response.body);

          if (response.statusCode == 200 || response.statusCode == 201) {
            print(
                "API call failed with status code  ${response.statusCode} : ${response.body}");
            print('Availability updated for ${daySchedule.day}');
          } else {
            ElegantNotification.error(
              animationDuration: const Duration(milliseconds: 600),
              width: 360,
              position: Alignment.bottomCenter,
              animation: AnimationType.fromBottom,
              title: const Text('Error'),
              description: Text('${response.body}'),
              onDismiss: () {},
            ).show(context);
            print(
                "API call failed with status code  ${response.statusCode} : ${response.body}");
            print('Failed to add availability for ${daySchedule.day}');
            print(response.body);
          }
        } catch (error) {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            position: Alignment.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text(
                "Erreur lors de l'ajout de disponibilité pour ${daySchedule.day}: $error"),
            onDismiss: () {},
          ).show(context);

          print(
              "Erreur lors de l'ajout de disponibilité pour ${daySchedule.day}: $error");
        }
      }
    }
    ElegantNotification.success(
      animationDuration: const Duration(milliseconds: 600),
      width: 360,
      position: Alignment.bottomCenter,
      animation: AnimationType.fromBottom,
      title: const Text('Modification bien enregistrer'),
      description: Text("Disponibilité bien mise à jour "),
      onDismiss: () {},
    ).show(context);
    setState(() {
      active = true;
    });
  }

  /* String findStaffAvailabilityIdByDay(String day) {
    // Iterate through the list of availabilities
    for (var availability in widget.staff.availability) {
      // Check if the availability's day matches the given day
      if (availability.day.toLowerCase() == day.toLowerCase()) {
        // Return the ID of the matching availability
        return availability.id.toString();
      }
    }
    // Return -1 if no matching availability is found
    return "-1";
  }*/
}

class DaySchedule {
  final String day;
  final String id;
  TimeOfDay startTime;
  TimeOfDay endTime;

  DaySchedule({
    required this.id,
    required this.day,
    required this.startTime,
    required this.endTime,
  });
}
