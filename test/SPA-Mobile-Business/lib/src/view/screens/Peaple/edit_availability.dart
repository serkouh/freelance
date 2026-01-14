import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/dashboard.dart';
import 'package:spabuisiness/src/view/screens/Peaple/ListStaff.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staff_class.dart';

import '../../../../../translation/drawer_tr.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

// ignore: must_be_immutable
class EditSchedulePage extends StatefulWidget {
  StaffMember staff;
  bool fromDrawer;

  EditSchedulePage({
    required this.staff,
    this.fromDrawer = false,
  });
  @override
  _EditSchedulePageState createState() => _EditSchedulePageState();
}

class _EditSchedulePageState extends State<EditSchedulePage> {
  List<DaySchedule> _daySchedules = [];
  List<DaySchedule> _salonData = [];
  final player = AudioPlayer();

  @override
  void initState() {
    DevLogger.log(widget.staff.availability);
    super.initState();
    print(widget.staff.availability);
    List<String> daysOfWeek = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche'
    ];
    processStaffAvailability(widget.staff.availability, daysOfWeek);
  }

  void processStaffAvailability(
      List<StaffAvailability> availabilitys, List<String> _daysOfWeek) async {
    Map<String, StaffAvailability?> availabilityMap = {};
    await fetchData();
    for (var availability in availabilitys) {
      availabilityMap[availability.day] = availability;
    }
    print(availabilityMap);

    // Initialize the updated schedules list with default values
    List<DaySchedule> updatedSchedules = [];

    // Loop through _daysOfWeek to ensure all days are covered
    for (var day in _daysOfWeek) {
      if (dayExistsInSalonData(day)) {
        if (availabilityMap.containsKey(day)) {
          // If availability information is available, update _daySchedules
          var staffAvailability = availabilityMap[day]!;
          updatedSchedules.add(DaySchedule(
            day: day,
            startTime: TimeOfDay(
              hour: int.parse(staffAvailability.startAt.split(":")[0]),
              minute: int.parse(staffAvailability.startAt.split(":")[1]),
            ),
            endTime: TimeOfDay(
              hour: int.parse(staffAvailability.endAt.split(":")[0]),
              minute: int.parse(staffAvailability.endAt.split(":")[1]),
            ),
          ));
        } else {
          // If availability information is not available, set the availability to '--'
          updatedSchedules.add(DaySchedule(
            day: day,
            startTime: TimeOfDay(hour: 0, minute: 0),
            endTime: TimeOfDay(hour: 0, minute: 0),
          ));
        }
      }
    }

    // Update the state with the updated schedules
    setState(() {
      _daySchedules = updatedSchedules;
    });
  }

  Future<void> fetchData() async {
    print(widget.staff.idsalon);
    try {
      final response = await http
          .get(Uri.parse('$apiurl/api/getSalonById/${widget.staff.idsalon}'));
      if (response.statusCode == 200) {
        // If the server returns a 200 OK response, parse the JSON
        List<dynamic> salonAvailabilityList =
            jsonDecode(response.body)['salon']['salon_availability'];

        // Convert the list of salon availability into a list of DaySchedule objects
        List<DaySchedule> daySchedules =
            salonAvailabilityList.map((availability) {
          return DaySchedule(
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

  // late SharedPreferences _prefs;
  // String selectedLanguage = '';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: MainColor,
        title: Text(("Modifier l'horaire").tr(context)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            if (widget.fromDrawer) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => dashboard()),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ListStaff()),
              );
            }
          },
        ),
      ),
      body: WillPopScope(
        onWillPop: () {
          if (widget.fromDrawer) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => dashboard()),
            );
            return Future.value(false);
          } else {
            return Future.value(true);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                '${("Disponibilité de").tr(context)} ${widget.staff.name}',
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
                          (_daySchedules[index].day).tr(context, listen: false),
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
                              "${("Début").tr(context, listen: false)} : ${_formatTime(_daySchedules[index].startTime)}",
                              style: TextStyle(
                                fontSize: 14,
                                color: _daySchedules[index].startTime.hour ==
                                            0 &&
                                        _daySchedules[index].startTime.minute ==
                                            0
                                    ? Colors
                                        .grey // Change color to grey if time is 00:00
                                    : MainColor,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color: _daySchedules[index].startTime.hour ==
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
                              '${("Fin").tr(context, listen: false)} : ${_formatTime(_daySchedules[index].endTime)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: _daySchedules[index].endTime.hour == 0 &&
                                        _daySchedules[index].endTime.minute == 0
                                    ? Colors
                                        .grey // Change border color to grey if time is 00:00
                                    : MainColor,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color: _daySchedules[index].endTime.hour ==
                                              0 &&
                                          _daySchedules[index].endTime.minute ==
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
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all<Color>(
                      verify() ? MainColor : Colors.grey),
                ),
                onPressed: () {
                  updateStaffAvailability();
                },
                child: Text(('Enregistrer').tr(context)),
              ),
            ),
          ],
        ),
      ),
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

  Future<void> _showTimePicker(
      BuildContext context, int index, bool isStartTime) async {
    TimeOfDay selectedTime = isStartTime
        ? _daySchedules[index].startTime
        : _daySchedules[index].endTime;

    DevLogger.log('===========================');
    DevLogger.log("Day schedule start ${_daySchedules[index].startTime}:");
    DevLogger.log("Day schedule end ${_daySchedules[index].endTime}:");
    DevLogger.log("Is start time: $isStartTime");
    DevLogger.log(selectedTime);
    DevLogger.log('===========================');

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

    DevLogger.log('===========================');
    DevLogger.log('PICKED');
    DevLogger.log(picked);
    DevLogger.log('===========================');

    if (picked != null && picked != selectedTime) {
      // Check if the selected time is within the salon's availability range for the day
      if (isStartTime) {
        if (_isWithinSalonAvailabilityRange(
            index, picked, _daySchedules[index].endTime)) {
          setState(() {
            _daySchedules[index].startTime = picked;
          });
        } else {
          // Show error dialog with error message and available hours
          showErrorDialog(
            context,
            "${'L\'heure de'.tr(context, listen: false)} ${("Début").tr(context, listen: false)} ${'sélectionnée est en dehors de la plage horaire de disponibilité du salon pour'.tr(context, listen: false)} ${(_daySchedules[index].day).tr(context, listen: false)}",
            _salonData,
          );
        }
      } else {
        DevLogger.log('====sss=======================');
        DevLogger.log(index);
        DevLogger.log(_daySchedules[index].startTime);
        DevLogger.log(_salonData[index].startTime);
        DevLogger.log(_salonData[index].endTime);
        DevLogger.log('========ssss===================');
        if (_isWithinSalonAvailabilityRange(
            index, _daySchedules[index].startTime, picked)) {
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
              "${'L\'heure de fin sélectionnée doit être postérieure à l\'heure de'.tr(context, listen: false)} ${("Début").tr(context, listen: false)} ${'pour'.tr(context, listen: false)} ${(_daySchedules[index].day).tr(context, listen: false)}",
              [],
            );
          }
        } else {
          // Show error dialog with error message and available hours
          showErrorDialog(
            context,
            "${'L\'heure de fin sélectionnée est en dehors de la plage horaire de disponibilité du salon pour'.tr(context, listen: false)} ${(_daySchedules[index].day).tr(context, listen: false)}",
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
          title: Text(
              ('Copier à partir de quel jour ?').tr(context, listen: false)),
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
                child:
                    Text((_daySchedules[index].day).tr(context, listen: false)),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(('Annuler').tr(context, listen: false)),
            ),
            ElevatedButton(
              onPressed: () {
                _copySchedule(selectedDayIndex, index);
                Navigator.of(context).pop();
              },
              child: Text(('Confirmer').tr(context, listen: false)),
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
                ('Error').tr(context),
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
                availableHours.isNotEmpty
                    ? ('Heures disponibles : ').tr(context)
                    : '',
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
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> updateStaffAvailability() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    for (var daySchedule in _daySchedules) {
      if (daySchedule.startTime != TimeOfDay(hour: 0, minute: 0) &&
          daySchedule.endTime != TimeOfDay(hour: 0, minute: 0)) {
        final startTimeFormatted =
            '${daySchedule.startTime.hour.toString().padLeft(2, '0')}:${daySchedule.startTime.minute.toString().padLeft(2, '0')}';
        final endTimeFormatted =
            '${daySchedule.endTime.hour.toString().padLeft(2, '0')}:${daySchedule.endTime.minute.toString().padLeft(2, '0')}';

        // Construct the request body
        String staffAvailability = findStaffAvailabilityIdByDay(
          daySchedule.day,
        );

        var requestBody = staffAvailability != '-1'
            ? jsonEncode({
                "day": daySchedule.day,
                "start_at": startTimeFormatted,
                "end_at": endTimeFormatted,
                "description": "Morning shift",
                "staff_availibility_id": staffAvailability,
              })
            : jsonEncode({
                "day": daySchedule.day,
                "start_at": startTimeFormatted,
                "end_at": endTimeFormatted,
                "description": "Morning shift",
                "staff_id": widget.staff.id,
              });

        DevLogger.log(requestBody);

        print('Request Body: $requestBody');
        try {
          // Make the API call
          final response = await http.post(
            staffAvailability != '-1'
                ? Uri.parse('$apiurl/api/updateStaffAvailability')
                : Uri.parse('$apiurl/api/StoreStaffAvailability'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
              'Authorization': authToken,
            },
            body: requestBody,
          );

          if (response.statusCode == 200 || response.statusCode == 201) {
            print("Disponibilité mise à jour pour ${daySchedule.day}");
          } else {
            DevLogger.log(response.body);
            final errorMessage = await FuncHelpers.googleTranslate(
              jsonDecode(response.body)['errors']
                  .values
                  .map((e) => e[0])
                  .toList()
                  .join(' and '),
              ignoreFr: false,
            );
            showError(errorMessage);
          }
        } catch (error) {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            position: Alignment.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text(
                "Erreur lors de la mise à jour de la disponibilité pour ${daySchedule.day}: $error"),
            onDismiss: () {},
          ).show(context);
          print(
              "Erreur lors de la mise à jour de la disponibilité pour ${daySchedule.day}: $error");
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
  }

  void showError(String message) {
    // Display error message to the user using ElegantNotification
    ElegantNotification.error(
      animationDuration: const Duration(milliseconds: 600),
      width: 360,
      position: Alignment.bottomCenter,
      animation: AnimationType.fromBottom,
      title: const Text('Error'),
      description: Text(message),
      onDismiss: () {},
    ).show(context);
  }

  String findStaffAvailabilityIdByDay(String day) {
    // Iterate through the list of availabilities
    DevLogger.log(widget.staff.availability);
    DevLogger.log(day);
    for (var availability in widget.staff.availability) {
      // Check if the availability's day matches the given day
      if (availability.day.toLowerCase() == day.toLowerCase()) {
        // Return the ID of the matching availability
        return availability.id.toString();
      }
    }
    // Return -1 if no matching availability is found
    return "-1";
  }
}

class DaySchedule {
  final String day;
  TimeOfDay startTime;
  TimeOfDay endTime;

  DaySchedule({
    required this.day,
    required this.startTime,
    required this.endTime,
  });
}
