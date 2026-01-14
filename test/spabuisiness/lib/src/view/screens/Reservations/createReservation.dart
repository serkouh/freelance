import 'dart:convert';

import 'package:calendar_view/calendar_view.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Chats/ClientModel.dart';
import 'package:spabuisiness/Screens/Peaple/staff_class.dart';
import 'package:spabuisiness/Screens/Reservations/List_reservations.dart';
import 'package:spabuisiness/src/constants/constants.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Reservations/Calender.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Services/serviceModel.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class Book extends StatefulWidget {
  @override
  _BookState createState() => _BookState();
}

class _BookState extends State<Book> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController addressController = TextEditingController();
  TextEditingController nomController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController telephoneController = TextEditingController();
  TextEditingController adresseController = TextEditingController();
  TextEditingController telephone2Controller = TextEditingController();
  bool creatingReservation = false;

  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  String? selectedOption;
  String? location;

  String notes = '';
  String adress = '';
  String couponCode = '';
  bool home = false;
  bool at_salon = false;
  int? selectedStaffIndex;
  String id_staff = '';
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController backupController = TextEditingController();
  bool reserving = false;
  bool isLoading = true;
  List<DayScheduleboom> _salonData = [];
  bool client = true;
  List<Reservation> placeses = [];
  List<Reservation> placeses_filtred = [];
  bool loading = false;
  List<CalendarEventData> _events = [];
  String at_salons = '';
  String at_home = "";
  String selectedHour = ''; // Variable to store the selected hour
  List<String> staffAvailabilityDates = [];
  List<String> staffAvailabilityhours = [];
  late SharedPreferences _prefs;

  List<Salon> allsallons = []; // aka: salons
  List<ServiceModel> allServices = []; //aka: services
  List<StaffData> allStaff = []; //aka: staff of the selected service
  Salon? salonDropdownValue;
  ServiceModel? dropdownValue;
  String? status;
  StaffData? staffDropdownValue;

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

          await GetServiceById(allsallons[0].id.toString(), allsallons[0].name);

          // if (allServices.isNotEmpty) {
          //   await getStaffByServiceById(allServices[0].id);
          // }
          await getStaffBySallonId(allsallons.first.id);
          await fetchStaffAvailability(
              staffDropdownValue?['id'].toString() ?? "",
              allServices[0].id.toString());
          //   await getAvailableDays(staffDropdownValue?['id'], allServices[0].id);
        }

        setState(() {
          salonDropdownValue = allsallons[0];
          dropdownValue = allServices[0];
          staffDropdownValue = allStaff[0];
        });
        _fetchAndStoreBookingDetails(dropdownValue!.id.toString());
        await FetchClients();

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

          print('Latest services 3: $latestServices');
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
              emailStaff: booking['user_offline']?['email'] ?? "",
              reservationNumber:
                  booking['user_offline']?['phone_number'].toString() ?? "",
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

/*  List<sf.Appointment> convertToAppointments(DateTime selectedDate) {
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
  }*/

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
      DevLogger.log("Availble dates " + response.body);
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

  Future<void> fetchStaffAvailability(String staffId, String service) async {
    print("staff availability " + staffId);

    try {
      final response = await http.post(
        Uri.parse('$apiurl/api/getDateFromStaff'),
        body: {
          'service_id': service,
          'staff_id': staffId,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true) {
          dynamic dateData = data['date'];

          if (dateData is List) {
            // Assuming 'date' contains a list of date strings
            staffAvailabilityDates = List<String>.from(dateData);
            //  print("service " + widget.serviceId);
            print("staff " + staffId);
            print(staffAvailabilityDates);
          } else if (dateData is Map) {
            print(staffAvailabilityDates);
            Map<String, String> dateMap = Map<String, String>.from(dateData);
            staffAvailabilityDates = dateMap.values.toList();
          } else {
            print('Error: Unexpected data format for "date"');
          }

          for (int a = 0; a < staffAvailabilityDates.length; a++) {
            staffAvailabilityDates[a] =
                "20" + staffAvailabilityDates[a] + " 00:00:00.000";
          }
          setState(() {});
        } else {
          print('Error: Invalid response structure ${response.body}');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  Future<void> fetchAvailableHours(String service, String staff) async {
    print("staff availability " + staff);
    try {
      final response = await http.post(
        Uri.parse('$apiurl/api/getHoursFromDate'),
        body: {
          'service_id': service,
          'staff_id': staff,
          'date': selectedDate.toString().substring(0, 10),
        },
      );
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['HoursDisponilble'] != null) {
          List<String> allHours = [];
          if (data['HoursDisponilble'] is Map) {
            allHours = (data['HoursDisponilble'] as Map<String, dynamic>)
                .values
                .where((hour) => hour is String)
                .cast<String>()
                .toList();
          } else {
            allHours = (data['HoursDisponilble'] as List<dynamic>)
                .where((hour) => hour is String)
                .cast<String>()
                .toList();
          }
          print("abcde");
          if (selectedDate.year == DateTime.now().year &&
              selectedDate.month == DateTime.now().month &&
              selectedDate.day == DateTime.now().day) {
            allHours = allHours.where((hour) {
              try {
                // Check if the hour is a valid date string before parsing
                if (hour != null && hour.isNotEmpty) {
                  DateTime parsedHour = DateTime.parse(hour);
                  return parsedHour.isAfter(DateTime.now());
                } else {
                  return false; // Invalid date format
                }
              } catch (e) {
                // Handle the error (print a message, log it, etc.)
                print('Error parsing hour: $hour');
                return false; // Assume invalid dates should be filtered out
              }
            }).toList();
          }

          // Convert filtered DateTime objects back to String
          staffAvailabilityhours =
              allHours.map((hour) => hour.toString()).toList();
          if (staffAvailabilityhours.isEmpty) {
            ElegantNotification.error(
              animationDuration: const Duration(milliseconds: 600),
              width: 360,
              position: Alignment.bottomCenter,
              animation: AnimationType.fromBottom,
              title: Text('Error'),
              description: Text("Pas d'heures disponibles."),
              onDismiss: () {},
            ).show(context);
          }

          setState(() {});
          print("aaaaaa" + staffAvailabilityhours.toString());
        } else {
          print('Error: Invalid response structure ${response.body}');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description:
            const Text('Failed to connect, incorrect identifier or password'),
        onDismiss: () {},
      ).show(context);
      return;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd");
    String formattedDate =
        dateFormat.format(DateTime.parse(staffAvailabilityDates[0]));
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(formattedDate).add(const Duration(days: 0)),
      firstDate: DateTime(2022),
      lastDate: DateTime(2101),
      selectableDayPredicate: preficate,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: MainColor,
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
            colorScheme: ColorScheme.light(
              primary: MainColor, // Button color
            ).copyWith(secondary: MainColor),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null &&
        staffAvailabilityDates.contains(pickedDate.toString())) {
      setState(() {
        selectedDate = pickedDate;
      });
      setState(() {
        loading = true;
      });
      await fetchAvailableHours(dropdownValue!.id.toString(),
          staffDropdownValue?['id'].toString() ?? "");
      setState(() {
        loading = false;
      });
    } else {}
  }

  List<Client> ListClient = [];
  Client? SelectedClient;

  Future<void> FetchClients() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    final url = Uri.parse('$apiurl/api/getClientBySalon');
    final response = await http.post(
      url,
      body: jsonEncode({
        'salon_id': salonDropdownValue?.id.toString() ?? "",
      }),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );
    print("-------------------------------------------------------");
    print(dropdownValue?.id.toString());
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      final List<dynamic> salonData = responseData['clients'];
      setState(() {
        ListClient = Client.listFromJson(salonData);
      });
      if (ListClient.isEmpty) {
        setState(() {
          client = false;
        });
      }
    } else {
      throw Exception('Failed to fetch salons');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();

    fetchalll();
  }

  late SharedPreferences _prefsss;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefsss = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefsss.getString('selectedLanguage') ?? 'Frensh';
    });
    at_salons = "Aller vers le salon";
    at_home = "Commandez le service a domicile";
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefsss.setString('selectedLanguage', language);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(("Resevation")),
          backgroundColor: MainColor,
        ),
        body: SingleChildScrollView(
            child: Padding(
          padding: const EdgeInsets.all(16.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            /*  if (at_salon) _buildCheckbox(at_salons),
              const SizedBox(height: 20.0),
              if (home) _buildCheckbox(at_home),
              const SizedBox(height: 20.0),
              AnimatedContainer(
                duration: Duration(milliseconds: 500),
                height: selectedOption == at_home ? 144.0 : 0.0,
                child: Visibility(
                  visible: selectedOption == at_home,
                  child: _buildSection(
                    title: ("Adresse"),
                    child: _buildTextField(
                      onChanged: (value) {
                        setState(() {
                          adress = value;
                        });
                        print(adress);
                      },
                      hintText: ("Entrez votre adresse ici"),
                    ),
                  ),
                ),
              ),
              AnimatedContainer(
                  duration: Duration(milliseconds: 500),
                  height: selectedOption == at_home ? 20.0 : 0.0,
                  child: Visibility(
                    child: Container(),
                  )),

              buildStaffSelectionUI(),*/
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                  // color: MainColor.withOpacity(0.9),
                  ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  Text(
                    "Choisir un salon",
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium!
                        .copyWith(color: MainColor),
                  ),
                  SizedBox(height: 10.0),
                  Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 6.0, horizontal: 10.0),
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
                              _buildTitle(('Salon')),
                            ],
                          ),
                        ),
                        SalonDropdownwidget(),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.0),
                  Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 6.0, horizontal: 10.0),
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
                              _buildTitle(('Service')),
                            ],
                          ),
                        ),
                        Dropdownwidget(),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 6.0, horizontal: 10.0),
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
                              _buildTitle(('Personnel')),
                            ],
                          ),
                        ),
                        StaffDropdownwidget(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  _buildSection2(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            GestureDetector(
                              onTap: staffAvailabilityDates.isEmpty
                                  ? null // Disable onTap if the list is empty
                                  : () => _selectDate(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8.0, horizontal: 12.0),
                                decoration: BoxDecoration(
                                  color: staffAvailabilityDates.isEmpty
                                      ? Colors
                                          .grey // Set to grey if the list is empty
                                      : MainColor,
                                  borderRadius: BorderRadius.circular(15.0),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.calendar_today,
                                        color: Colors.white),
                                    SizedBox(width: 8.0),
                                    Text(
                                      ("Choisir Date"),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            loading
                                ? CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.pink),
                                  )
                                : GestureDetector(
                                    onTap: staffAvailabilityhours.isNotEmpty
                                        ? () => _showAvailableHours(
                                                context, staffAvailabilityhours,
                                                () {
                                              setState(() {});
                                            })
                                        : null,
                                    child: Opacity(
                                      opacity: staffAvailabilityhours.isNotEmpty
                                          ? 1.0
                                          : 0.5,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8.0, horizontal: 12.0),
                                        decoration: BoxDecoration(
                                          color: MainColor,
                                          borderRadius:
                                              BorderRadius.circular(15.0),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.access_time,
                                                color: Colors.white),
                                            SizedBox(width: 8.0),
                                            Text(
                                              ("Choisir l'heure"),
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${("Date choisi:")}  ${selectedDate.toLocal().toString().substring(0, 10)} | ${selectedTime.format(context)}',
                              style: TextStyle(
                                fontSize: 16.0,
                                color: MainColor,
                                fontWeight: FontWeight
                                    .bold, // Added fontWeight: FontWeight.bold
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // const SizedBox(height: 20.0),

                  // Option Section

                  if (client) _buildTitle(('Client')),
                  if (client) SizedBox(height: 5),
                  if (client) buildDropdownwidgetClient(),
                  if (client) SizedBox(height: 15),

                  if (!client) SizedBox(height: 5),
                  if (!client)
                    Container(
                      padding: EdgeInsets.all(12.0),
                      margin: EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(
                          color: MainColor,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTitle(('Nom Client')),
                          SizedBox(height: 5),
                          _buildTextFormField(
                              ('Nom'), TextInputType.text, nomController,
                              (String? val) {
                            if (val != null && val.trim().isEmpty) {
                              return "Champ requis";
                            }
                            return null;
                          }),
                          SizedBox(height: 15),
                          /* _buildTitle(
                              translate('Email'),
                            ),
                            SizedBox(height: 5),
                            _buildTextFormField(
                                translate('Email'),
                                TextInputType.emailAddress,
                                emailController, (String? val) {
                              if (val != null && val.trim().isEmpty) {
                                return "Champ requis"
                                    .tr(context, listen: false);
                              } else if (val != null &&
                                  !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                      .hasMatch(val)) {
                                return "Entrer un email valide"
                                    .tr(context, listen: false);
                              }
                              return null;
                            }),
                            SizedBox(height: 15),
                          _buildTitle(('Numéro de téléphone')),
                          SizedBox(height: 5),
                          _buildTextFormField(
                              ('Téléphone'),
                              TextInputType.number,
                              telephoneController, (String? val) {
                            if (val != null && val.trim().isEmpty) {
                              return "Champ requis";
                            }
                            return null;
                          }),*/
                          SizedBox(height: 15),
                        ],
                      ),
                    ),

                  /* Text(
                    "Saisir les informations du reservation",
                    style: TextStyle(color: MainColor),
                  ),*/
                  SizedBox(height: 5),
                  _buildTitle(('Adresse')),
                  SizedBox(height: 5),
                  AdressOption(),
                  if (location == "Commandez le service à domicile")
                    SizedBox(height: 15),
                  if (location == "Commandez le service à domicile")
                    _buildTitle('Entrer votre adress'),
                  if (location == "Commandez le service à domicile")
                    SizedBox(height: 5),
                  if (location == "Commandez le service à domicile")
                    Container(
                      child: TextFormField(
                        scrollPadding: EdgeInsets.all(5),
                        maxLines: 3,
                        minLines: 1,
                        style: TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          labelText: ("Adresse"),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(color: Colors.grey),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            borderSide: BorderSide(
                              color: Colors.grey,
                              width: 2.0,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey[200],
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 7,
                        child: Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(height: 15),
                              _buildTitle(('Téléphone')),
                              SizedBox(height: 5),
                              _buildTextFormField(
                                  ('Numéro de téléphone'),
                                  TextInputType.number,
                                  telephone2Controller, (String? val) {
                                if (val != null && val.trim().isEmpty) {
                                  return "Champ requis";
                                }
                                return null;
                              }),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(height: 15),
                            _buildTitle(('Status')),
                            SizedBox(height: 5),
                            Statusdropdown(),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20.0),

// Coupon Code Section
                  /*   _buildSection(
                title: 'Coupon Code',
                child: _buildTextField(
                  onChanged: (value) {
                    setState(() {
                      couponCode = value;
                    });
                  },
                  hintText: 'Enter your coupon code here',
                ),
              ),
              const SizedBox(height: 20.0),*/

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      !creatingReservation
                          ? Center(
                              child: ElevatedButton.icon(
                                onPressed: creatingReservation
                                    ? null
                                    : () async {
                                        /*if (_formKey.currentState!.validate()) {
                                          
                                        }*/
                                        storeBooking();
                                      },
                                style: ButtonStyle(
                                  shape: MaterialStateProperty.all<
                                      RoundedRectangleBorder>(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          20.0), // Set border radius here
                                    ),
                                  ),
                                ),
                                icon: creatingReservation
                                    ? Icon(
                                        Icons.loop_rounded,
                                        color: Colors.white,
                                      )
                                    : Icon(
                                        Icons.save,
                                        color: Colors.white,
                                      ),
                                label: Text(
                                  creatingReservation
                                      ? ('Chargement...')
                                      : ('Enregistrer'),
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            )
                          : CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.blue),
                            ),
                      const SizedBox(height: 12.0),
                      /*  Text(
                          "${widget.price.toString()} Dh",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: MainColor,
                          ),
                        )
                  Text(
                    '${translate("Prix",  )}: ${calculateTotalPrice()} Dh',
                    style: TextStyle(
                      fontSize: 16.0,
                      color: MainColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),*/
                    ],
                  ),
                ],
              ),
            ),
          ]),
        )));
  }

  /*String calculateTotalPrice() {
    return widget.price;
  }*/

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9), // Light gray background
        borderRadius: BorderRadius.circular(15.0),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              color: MainColor,
            ),
          ),
          const SizedBox(height: 12.0),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required ValueChanged<String> onChanged,
    required String hintText,
  }) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildSection2({required Widget child}) {
    return Container(
      padding: EdgeInsets.all(12.0),
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: MainColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
        ],
      ),
    );
  }

  Widget _buildCheckbox(String option) {
    bool isSelected = selectedOption == option;

    return GestureDetector(
      onTap: () {
        setState(() {
          isSelected = !isSelected;
          selectedOption = option;
        });
      },
      child: Container(
        height: 50,
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: isSelected ? MainColor : Colors.white,
          borderRadius: BorderRadius.circular(15.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  isSelected = value ?? false;
                  selectedOption = isSelected ? option : null;
                });
              },
              activeColor: MainColor,
            ),
            const SizedBox(width: 8.0),
            Text(
              option,
              style: TextStyle(
                fontSize: 16.0,
                color: isSelected ? Colors.white : MainColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool preficate(DateTime day) {
    // If initialDate is provided, check if it's selectable
    if (day.isAtSameMomentAs(selectedDate)) {
      return staffAvailabilityDates.contains(selectedDate.toString());
    }

    // Check if the day is selectable
    return staffAvailabilityDates.contains(day.toString());
  }

  /* Future<void> _selectDate(BuildContext context) async {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd");
    String formattedDate =
        dateFormat.format(DateTime.parse(staffAvailabilityDates[0]));
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(formattedDate).add(const Duration(days: 0)),
      firstDate: DateTime(2022),
      lastDate: DateTime(2101),
      selectableDayPredicate: preficate,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: const MainColor,
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
            colorScheme: const ColorScheme.light(
              primary: MainColor, // Button color
            ).copyWith(secondary: const MainColor),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null &&
        staffAvailabilityDates.contains(pickedDate.toString())) {
      setState(() {
        selectedDate = pickedDate;
      });
      setState(() {
        loading = true;
      });
      await fetchAvailableHours();
      setState(() {
        loading = false;
      });
    } else {}
  }*/

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: MainColor,
            buttonTheme: const ButtonThemeData(
              textTheme: ButtonTextTheme.primary,
            ),
            colorScheme: ColorScheme.light(
              primary: MainColor, // Button color
            ).copyWith(secondary: MainColor),
          ),
          child: child!,
        );
      },
    );
    if (pickedTime != null && pickedTime != selectedTime) {
      setState(() {
        selectedTime = pickedTime;
      });
    } else {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: const Text(
            'Échec de la connexion, identifiant ou mot de passe incorrect'),
        onDismiss: () {},
      ).show(context);
    }
  }

  Widget buildStaffSelectionUI() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 3,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ("Choisir un staff") + ' :',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: MainColor),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            itemCount: allStaff.length,
            itemBuilder: (context, index) {
              bool isSelected = selectedStaffIndex == index;

              return GestureDetector(
                onTap: () async {
                  setState(() {
                    id_staff = allStaff[index]['id'];
                    selectedStaffIndex = isSelected ? null : index;
                  });
                  print("tapepd");

                  await getAvailableDays(
                      allStaff[index]['id'], dropdownValue?.id ?? 0);
                },
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  //  margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? MainColor
                        : Colors.white, // Change color here
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage:
                                NetworkImage(allStaff[index]['name']),
                          ),
                          SizedBox(width: 10),
                          Container(
                              width: MediaQuery.of(context).size.width - 200,
                              child: Text(
                                allStaff[index]['name'],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      isSelected ? Colors.white : Colors.black,
                                ),
                              )),
                        ],
                      ),
                      Checkbox(
                        value: isSelected,
                        onChanged: (bool? value) async {
                          setState(() {
                            id_staff = allStaff[index]['id'];
                            selectedStaffIndex = value! ? index : null;
                          });
                          print("tapepd");
                          await fetchStaffAvailability(
                              allStaff[index]['id'].toString(), "0");
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          /* SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (selectedStaffIndex != null) {
                Staff selectedStaff = stf[selectedStaffIndex!];
                // Do something with the selected staff
                print(
                  'Selected Staff: ${selectedStaff.name}, ID: ${selectedStaff.id}',
                );
              } else {
                // Handle the case where no staff is selected
                print('No staff selected');
              }
            },
            child: Text('Confirm Selection'),
          ),*/
        ],
      ),
    );
  }

  String selectAvailableHourText() {
    if (selectedLanguage == "English") {
      return 'Select Available Hour';
    } else if (selectedLanguage == "Arabic") {
      return 'اختر الساعة المتاحة';
    } else if (selectedLanguage == "French") {
      return 'Sélectionnez l\'heure disponible';
    } else {
      return "Sélectionnez l\'heure disponible  ";
    }
  }

  void _showAvailableHours(
      BuildContext context, List<dynamic> availableHours, Function doit) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectAvailableHourText(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: List.generate(availableHours.length, (index) {
                          String hour = availableHours[index];
                          return ListTile(
                            title: Text(hour.substring(0, 5)),
                            leading: Radio<String>(
                              value: hour,
                              groupValue: selectedHour,
                              onChanged: (String? value) {
                                setState(() {
                                  selectedHour = value!;
                                  selectedTime = TimeOfDay(
                                      hour: int.parse(
                                          selectedHour.substring(0, 2)),
                                      minute: int.parse(
                                          selectedHour.substring(3, 5)));
                                });
                              },
                            ),
                            onTap: () {
                              selectedHour = hour;
                              setState(() {});
                            },
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        selectedHour = selectedHour;
                        selectedTime = TimeOfDay(
                            hour: int.parse(selectedHour.substring(0, 2)),
                            minute: int.parse(selectedHour.substring(3, 5)));
                      });
                      print('Selected hour: $selectedHour');
                      doit();
                      Navigator.pop(context);
                    },
                    child: const Text('Confirm'),
                  ),
                ],
              ),
            );
          },
        );
      },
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
          hint: Text((" No Salon")),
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
          hint: Text(("No Staff")),
          padding: EdgeInsets.only(left: 5),
          value: staffDropdownValue,
          onChanged: (StaffData? newValue) {
            if (newValue != null) {
              setState(() {
                staffDropdownValue = newValue;
              });
              /*_fetchAndStoreBookingDetails(
                newValue['id'].toString(),
              );
              getgreydays();*/
              getAvailableDays(newValue['id'], dropdownValue?.id ?? 0);
              fetchStaffAvailability(newValue['id'].toString(),
                  dropdownValue?.id.toString() ?? '0');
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
                  "${value['name']}${Prefs.getUserRole().toLowerCase() == 'staff' ? " (Moi)" : ''}",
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
          hint: Text(("No Services")),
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

  Widget Statusdropdown() {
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
          value: status,
          onChanged: (String? newValue) {
            setState(() {
              status = newValue!;
            });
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
          items: <String>['reçu', 'accepté', 'traité', 'annulé']
              .map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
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

  Widget buildDropdownwidgetClient() {
    return Row(
      children: [
        Container(
          height: 45,
          width: MediaQuery.of(context).size.width * 0.9 - 150,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(
              color: Colors.grey[900]!,
              width: 1,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Client>(
              hint: Text(("Client")),
              value: SelectedClient,
              onChanged: (Client? newValue) {
                setState(() {
                  SelectedClient = newValue!;
                });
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
              items: ListClient.map<DropdownMenuItem<Client>>((Client value) {
                return DropdownMenuItem<Client>(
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
        ),
        SizedBox(
            width: 10), // Add some spacing between the dropdown and the button
        ElevatedButton(
          onPressed: () {
            setState(() {
              client = !client;
            });
          },
          child: Text(('Ajouter un client')),
        ),
      ],
    );
  }

  Widget _buildTextFormField(
      String labelText,
      TextInputType t,
      TextEditingController controller,
      String? Function(String?) validationCallback) {
    return SizedBox(
      // height: 45,
      child: TextFormField(
        style: TextStyle(fontSize: 14),
        decoration: InputDecoration(
          labelText: labelText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(
              color: Colors.grey,
              width: 2.0,
            ),
          ),
          filled: true,
          fillColor: Colors.grey[200],
          labelStyle: TextStyle(color: Colors.grey),
        ),
        keyboardType: t,
        controller: controller,
        validator: validationCallback,
      ),
    );
  }

  Widget AdressOption() {
    return Container(
      height: 45,
      width: MediaQuery.of(context).size.width * 0.9,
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
          hint: Text("  Location"),
          value: location,
          onChanged: (String? newValue) {
            setState(() {
              location = newValue!;
            });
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
          items: <String>[
            'Aller vers le salon de coiffure',
            'Commandez le service à domicile'
          ].map<DropdownMenuItem<String>>((String value) {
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

  String formatTime(TimeOfDay timeOfDay) {
    // Create a DateTime object with the current date and provided time
    final now = DateTime.now();
    final dateTime = DateTime(
        now.year, now.month, now.day, timeOfDay.hour, timeOfDay.minute);

    // Create a DateFormat object with the desired time format
    final format = DateFormat('HH:mm:ss');

    // Format the DateTime object and return the formatted time
    final formattedTime = format.format(dateTime);
    DevLogger.log(formattedTime);
    return formattedTime;
  }

  Future<void> storeBooking() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + Prefs.getAuthToken();
    try {
      setState(() {
        creatingReservation = true;
      });
      final offlineclient = {
        //  'email': emailController.text,
        'phone_number': telephoneController.text,
        'name': nomController.text,
      };

      String clientId = client ? SelectedClient!.id.toString() : "";
      final userOffline = SelectedClient != null ? '' : offlineclient;
      print(clientId);
      DevLogger.log(clientId);
      DevLogger.log(telephone2Controller.text);
      Map<String, dynamic> bookingData = {
        "date": selectedDate.toString().substring(0, 10),
        "staff_id":
            staffDropdownValue?['id'].toString() ?? "", //selectedSalon!.id,
        "service_id": dropdownValue?.id.toString() ??
            "", // service id (he called it staff for some reason :( )
        "hour": formatTime(selectedTime),
        if (clientId != "") "client_id": clientId,
        "payment_status": "Non payé",
        "booking_status": status,
        "phone_number": telephone2Controller.text,
        "coupon": '',
        "description": "Description of the booking",
        'user_offline': userOffline,
        'at_address':
            location == 'Commandez le service à domicile' ? 'client' : 'salon',
      };

      final response = await http.post(
        Uri.parse('$apiurl/api/storeBooking'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': authToken,
        },
        body: jsonEncode(bookingData),
      );
      print('Booking Data:');
      bookingData.forEach((key, value) {
        print('$key: $value');
      });
      print(response.body);
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          jsonDecode(response.body)['status'] == 'success') {
        showSuccessDialog(context);
      } else {
        final data = json.decode(response.body);
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text(data['errors'].isNotEmpty
              ? data['errors'].values.map((val) => val[0]).join('\n')
              : data['message']),
          onDismiss: () {},
        ).show(context);
        print("POST request failed with status: ${response.statusCode}");
        // final data (response.body);
        // if(res)
      }
    } catch (error) {
      DevLogger.log(error.toString());
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: Text('Error'),
        description:
            Text("Une erreur inconnue s'est produite, réessayez plus tard."),
        onDismiss: () {},
      ).show(context);
      print('Error: $error');
    }
    setState(() {
      creatingReservation = false;
    });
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
                    ('Félicitations !'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    ('Reservation bien cree'),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      // style: ElevatedButton.styleFrom(
                      //   primary:
                      //       Color(0xFF005187), // Change to your desired color
                      // ),
                      child: Text(
                        ('OK'),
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
