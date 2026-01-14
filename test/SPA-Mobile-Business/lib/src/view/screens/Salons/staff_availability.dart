import 'dart:convert';

import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_user_guildance/flutter_user_guildance.dart';
import 'package:just_audio/just_audio.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staff_class.dart';
import 'package:spabuisiness/src/view/screens/Salons/ListSalon.dart';
import 'package:spabuisiness/src/view/screens/Salons/staffChips.dart';

import '../../../../../translation/drawer_tr.dart';

class edit_staff_availability extends StatefulWidget {
  final String IDsalon;
  const edit_staff_availability({
    Key? key,
    required this.IDsalon,
  }) : super(key: key);
  @override
  _edit_staff_availabilityState createState() =>
      _edit_staff_availabilityState();
}

class _edit_staff_availabilityState extends State<edit_staff_availability> {
  final UserGuidanceController userGuidanceController =
      UserGuidanceController();
  List<DaySchedule> _daySchedules = [];
  List<DaySchedule> _salonData = [];
  final player = AudioPlayer();

  List<StaffMember> staffMembers = [];

  List<String> daysOfWeek = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];
  String selectedLanguage = '';
  late SharedPreferences _prefs;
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

  fetchalll() async {
    DevLogger.log("Salon id: ${widget.IDsalon}");
    _prefs = await SharedPreferences.getInstance();

    staffMembers = await fetchSalonStaff(
        int.parse(_prefs.getString('id').toString()), 'spaOwner');
    staffMembers = staffMembers
        .where((staff) => staff.idsalon == widget.IDsalon.toString())
        .toList();
    await fetchData();
    staffMembers.forEach((staff) {
      print('Name: ${staff.name}');
      print('Role: ${staff.role}');
      print('Email: ${staff.email}');
      print('Phone Number: ${staff.phoneNumber}');
      print('Avatar URL: ${staff.avatarUrl}');
      staff.onEditPressed();
      print('---------------------');
    });

    setState(() {});
    _checkAndShowGuidance();
    // Return an empty list if there is an error
  }

  Future<void> _checkAndShowGuidance() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasShownGuidance = prefs.getBool('hasShownGuidance3') ?? false;

    if (!hasShownGuidance) {
      // Show the guidance
      userGuidanceController.show(group: 1);

      // Set the flag to true so it won't show again
      await prefs.setBool('hasShownGuidance3', true);
    }
  }

  // Future<List<StaffMember>> fetchStaffBySallonId(int userId, String role) async {
  //   final url = Uri.parse('$apiurl/api/getStaffBySalon/${widget.IDsalon}');
  //   final response = await http.get(url);
  //   print(response.body);
  //   if (response.statusCode == 200 || response.statusCode == 201) {
  //     final Map<String, dynamic> responseData = jsonDecode(response.body);
  //     final List<dynamic> staffData = responseData['message'];

  //     return staffData.map((staffJson) {
  //       final user = staffJson['user'];
  //       List<dynamic> mediaList = user['media'] as List<dynamic>;

  //       String mainImage = mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';
  //       return StaffMember(
  //         idsalon: ['salon_id'].toString(),
  //         availability: parseStaffAvailabilities(jsonEncode(user['staff_availability'])),
  //         id: user['id'].toString(),
  //         avatarUrl: mainImage,
  //         name: user['name'],
  //         role: user['role'],
  //         email: user['email'],
  //         phoneNumber: user['phone_number'] ?? '',
  //         onEditPressed: () {
  //           print('Edit button pressed');
  //         },
  //       );
  //     }).toList();
  //   } else {
  //     throw Exception('Failed to fetch salon staff');
  //   }
  // }

  Future<List<StaffMember>> fetchSalonStaff(int userId, String role) async {
    final url = Uri.parse('$apiurl/api/getSalonByUserId');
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
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      final List<dynamic> staffData = responseData['salon_staff'];

      return staffData.map((staffJson) {
        final user = staffJson['user'];
        List<dynamic> mediaList = user['media'] as List<dynamic>;

        String mainImage =
            mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';
        return StaffMember(
          idsalon: user['salon_user'][0]['salon_id'].toString(),
          availability:
              parseStaffAvailabilities(jsonEncode(user['staff_availability'])),
          id: user['id'].toString(),
          avatarUrl: mainImage,
          name: user['name'],
          role: user['role'],
          email: user['email'],
          phoneNumber: user['phone_number'] ?? '',
          onEditPressed: () {
            print('Edit button pressed');
          },
        );
      }).toList();
    } else {
      throw Exception('Failed to fetch salon staff');
    }
  }

  List<StaffAvailability> parseStaffAvailabilities(String jsonStr) {
    final List<dynamic> parsedList = json.decode(jsonStr);
    return parsedList.map((json) => StaffAvailability.fromJson(json)).toList();
  }

  StaffMember? chosen_satff;
  @override
  void initState() {
    super.initState();
    print(widget.IDsalon);
    // _loadLanguage();
    fetchalll();
  }

  void processStaffAvailability(
      List<StaffAvailability> availabilitys, List<String> _daysOfWeek) async {
    Map<String, StaffAvailability?> availabilityMap = {};

    for (var availability in availabilitys) {
      availabilityMap[availability.day] = availability;
    }
    print(availabilityMap);

    List<DaySchedule> updatedSchedules = [];

    for (var day in _daysOfWeek) {
      if (dayExistsInSalonData(day)) {
        if (availabilityMap.containsKey(day)) {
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
          updatedSchedules.add(DaySchedule(
            day: day,
            startTime: TimeOfDay(hour: 0, minute: 0),
            endTime: TimeOfDay(hour: 0, minute: 0),
          ));
        }
      }
    }

    setState(() {
      _daySchedules = updatedSchedules;
    });
  }

  Future<void> fetchData() async {
    try {
      final response = await http
          .get(Uri.parse('$apiurl/api/getSalonById/${widget.IDsalon}'));
      if (response.statusCode == 200) {
        List<dynamic> salonAvailabilityList =
            jsonDecode(response.body)['salon']['salon_availability'];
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
        throw Exception('Failed to load data');
      }
    } catch (error) {
      print('Error fetching data: $error');
    }
  }

  bool dayExistsInSalonData(String day) {
    String lowerCaseDay = day.toLowerCase();

    if (_salonData.isNotEmpty) {
      return _salonData
          .any((schedule) => schedule.day.toLowerCase() == lowerCaseDay);
    } else {
      return false;
    }
  }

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
              "Remplissez les éléments de la première étape, puis passez à la seconde étape.",
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 16.0, top: 16, right: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomizChips(
                      reload: fetchalll,
                      salonID: widget.IDsalon,
                      staffMembers: staffMembers,
                      onChanged: (options) {
                        if (options != null) {
                          processStaffAvailability(
                              options.availability, daysOfWeek);
                          setState(() {
                            chosen_satff = options;
                          });
                        }
                      },
                    ),
                  ],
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
                            (_daySchedules[index].day)
                                .tr(context, listen: false),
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
                                '${("Début").tr(context, listen: false)} : ${_formatTime(_daySchedules[index].startTime)}',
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
                                '${("Fin").tr(context, listen: false)} : ${_formatTime(_daySchedules[index].endTime)}',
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
                            verify() ? MainColor : Colors.grey),
                      ),
                      onPressed: () {
                        updateStaffAvailability();
                      },
                      child: Text(('Enregistrer ce staff').tr(context)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all<Color>(
                            true ? MainColor : Colors.grey),
                      ),
                      onPressed: () {
                        /*  if (verify()) {
                    } else {
                      ElegantNotification.error(
                        animationDuration: const Duration(milliseconds: 600),
                        width: 360,
                        position: Alignment.bottomCenter,
                        animation: AnimationType.fromBottom,
                        title: const Text('Erreur'),
                        description:
                            Text('Veuillez sélectionner au moins un jour.'),
                        onDismiss: () {},
                      ).show(context);
                    }*/
                        updateStaffAvailability();
                        showSuccessDialog(context);
                      },
                      child: Text(('Terminer').tr(context)),
                    ),
                  ),
                ],
              )
            ],
          ),
        )));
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
      if (isStartTime) {
        if (_isWithinSalonAvailabilityRange(picked, index)) {
          setState(() {
            _daySchedules[index].startTime = picked;
          });
        } else {
          showErrorDialog(
            context,
            "L'heure de ${("Début").tr(context, listen: false)} sélectionnée est en dehors de la plage horaire de disponibilité du salon pour ${(_daySchedules[index].day).tr(context, listen: false)}",
            _salonData,
          );
        }
      } else {
        print("I'm here");

        if (_isWithinSalonAvailabilityRange(picked, index)) {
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
              "L'heure de fin sélectionnée doit être postérieure à l'heure de ${("Début").tr(context, listen: false)} pour ${(_daySchedules[index].day).tr(context, listen: false)}",
              [],
            );
          }
        } else {
          showErrorDialog(
            context,
            "L'heure de fin sélectionnée est en dehors de la plage horaire de disponibilité du salon pour ${(_daySchedules[index].day).tr(context, listen: false)}",
            _salonData,
          );
        }
      }
    }
  }

  bool _isWithinSalonAvailabilityRange(TimeOfDay time, int index) {
    if (_salonData.isNotEmpty) {
      DaySchedule dayAvailability = _salonData.firstWhere(
        (availability) =>
            availability.day.toLowerCase() ==
            (_daySchedules[index].day).tr(context, listen: false).toLowerCase(),
        orElse: () => DaySchedule(
          day: '',
          startTime: TimeOfDay(hour: 0, minute: 0),
          endTime: TimeOfDay(hour: 0, minute: 0),
        ),
      );

      var startAt = dayAvailability.startTime;
      var endAt = dayAvailability.endTime;

      return (time.hour > startAt.hour ||
              (time.hour == startAt.hour && time.minute >= startAt.minute)) &&
          (time.hour < endAt.hour ||
              (time.hour == endAt.hour && time.minute <= endAt.minute));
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
                availableHours.isNotEmpty
                    ? ('Heures disponibles : ').tr(context, listen: false)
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
              child: Text(('OK').tr(context, listen: false)),
            ),
          ],
        );
      },
    );
  }

  Future<void> updateStaffAvailability() async {
    print("executing");
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    for (var daySchedule in _daySchedules) {
      if (daySchedule.startTime != TimeOfDay(hour: 0, minute: 0) &&
          daySchedule.endTime != TimeOfDay(hour: 0, minute: 0)) {
        final startTimeFormatted =
            '${daySchedule.startTime.hour.toString().padLeft(2, '0')}:${daySchedule.startTime.minute.toString().padLeft(2, '0')}';
        final endTimeFormatted =
            '${daySchedule.endTime.hour.toString().padLeft(2, '0')}:${daySchedule.endTime.minute.toString().padLeft(2, '0')}';

        String staffAvailability =
            findStaffAvailabilityIdByDay(daySchedule.day, chosen_satff!);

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
                "staff_id": chosen_satff!.id,
              });

        DevLogger.log(requestBody);

        // var requestBody = jsonEncode({
        //   "day": daySchedule.day,
        //   "start_at": startTimeFormatted,
        //   "end_at": endTimeFormatted,
        //   "description": "Morning shift",
        //   "staff_availibility_id": findStaffAvailabilityIdByDay(daySchedule.day, chosen_satff!),
        // });

        print('Request Body: $requestBody');
        try {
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
            ElegantNotification.error(
              animationDuration: const Duration(milliseconds: 600),
              width: 360,
              position: Alignment.bottomCenter,
              animation: AnimationType.fromBottom,
              title: const Text('Error'),
              description: Text('${response.body}'),
              onDismiss: () {},
            ).show(context);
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
                "Erreur lors de la mise à jour de la disponibilité pour ${daySchedule.day}: $error"),
            onDismiss: () {},
          ).show(context);
          print(
              "Erreur lors de la mise à jour de la disponibilité pour ${daySchedule.day}: $error");
        }
      } else {
        print("ssssssssssssssssss");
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

  String findStaffAvailabilityIdByDay(String day, StaffMember staff) {
    for (var availability in staff.availability) {
      if (availability.day.toLowerCase() == day.toLowerCase()) {
        return availability.id.toString();
      }
    }
    return "-1";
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
                    ('Félicitations !').tr(context, listen: false),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    ('Salon bien cree').tr(context, listen: false),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => ListSalons()),
                        );
                      },
                      // style: ElevatedButton.styleFrom(
                      //   primary:
                      //       Color(0xFF005187), // Change to your desired color
                      // ),
                      child: Text(
                        ('OK').tr(context, listen: false),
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
