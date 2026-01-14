import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/models/reservation.dart';
import 'package:spabuisiness/src/services/db/prefs.dart';
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:spabuisiness/src/state/providers/settings/selected_lang_provider.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/utils/func_helper.dart';
import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Reservations/Calender.dart';
import 'package:spabuisiness/src/view/screens/Reservations/edit_reservation_calender.dart';
import 'package:spabuisiness/src/view/screens/Reservations/local_widgets/reservation_info_card.dart';
import 'package:spabuisiness/src/view/screens/Salons/SalonClass.dart';
import 'package:spabuisiness/src/view/screens/Services/serviceModel.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class DayScheduleDialog extends StatefulWidget {
  ServiceModel staff;
  final Salon salon;
  final int staffMemberId;
  final List<Reservation> bookings;

  final DayScheduleboom scedule;
  final List<Appointment> appointments;
  DateTime date;
  DayScheduleDialog({
    required this.appointments,
    required this.scedule,
    required this.staff,
    required this.date,
    required this.staffMemberId,
    required this.bookings,
    required this.salon,
  });
  @override
  _DayScheduleDialogState createState() => _DayScheduleDialogState();
}

class _DayScheduleDialogState extends State<DayScheduleDialog> {
  late List<Appointment> _appointments;
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  bool loading = true;
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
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
    super.initState();
    _loadAvailbleDatesForStaff();
    _loadLanguage();
    // DevLogger.log("Log Staff Id: ${widget.staffMemberId}");
  }

  void _loadAppointments() {
    _appointments =
        List.from(widget.appointments); // Make a copy of existing appointments

    // Get the starting and ending times of the schedule
    DateTime startTime = DateTime(
        widget.date.year,
        widget.date.month,
        widget.date.day,
        widget.scedule.startTime.hour,
        widget.scedule.startTime.minute);
    DateTime endTime = DateTime(
        widget.date.year,
        widget.date.month,
        widget.date.day,
        widget.scedule.endTime.hour,
        widget.scedule.endTime.minute);

    // Create "unavailable" appointments
    Appointment unavailableStart = Appointment(
      startTime: DateTime(
          widget.date.year, widget.date.month, widget.date.day, 7, 0, 0),
      // endTime: startTime,
      endTime: staffShiftStartDate ?? startTime,
      subject: 'Personnel indisponible'.tr(context, listen: false),
      color: const Color.fromARGB(
          255, 197, 45, 34), // You can adjust the color as needed
    );

    Appointment unavailableEnd = Appointment(
      // startTime: endTime,
      startTime: staffShiftEndDate ?? endTime,
      // endTime: DateTime(widget.date.year, widget.date.month, widget.date.day).add(Duration(days: 1)),

      endTime: DateTime(
          widget.date.year, widget.date.month, widget.date.day, 24, 0, 0),
      subject: 'Personnel indisponible'.tr(context, listen: false),
      color: const Color.fromARGB(
          255, 197, 45, 34), // You can adjust the color as needed
    );

    // Add "unavailable" appointments to the list
    _appointments.add(unavailableStart);
    _appointments.add(unavailableEnd);
  }

  List staffAvailableHours = [];
  DateTime? staffShiftStartDate;
  DateTime? staffShiftEndDate;
  Future<void> _loadAvailbleDatesForStaff() async {
    DevLogger.log('===========================');
    DevLogger.log(widget.staff.id);
    DevLogger.log(widget.staffMemberId);
    DevLogger.log(widget.date);
    DevLogger.log('===========================');
    try {
      // var headers = {'Content-Type': 'application/json', 'Authorization': 'Bearer ${Prefs.getAuthToken()}'};
      final response = await SPAHttpClient().post(
        '/getHoursFromDate',
        body: {
          "date": "${widget.date.year}-${widget.date.month}-${widget.date.day}",
          "staff_id": widget.staffMemberId.toString(),
          "service_id": widget.staff.id.toString(),
        },
      );

      if (response.statusCode == 200) {
        DevLogger.log(response.body);
        final data = jsonDecode(response.body);
        if (data['status']) {
          setState(() {
            staffAvailableHours = data['HoursDisponilble'];
            staffShiftStartDate = DateTime(
                widget.date.year,
                widget.date.month,
                widget.date.day,
                int.parse(staffAvailableHours.first.toString().split(':')[0]),
                int.parse(staffAvailableHours.first.toString().split(':')[2]));
            staffShiftEndDate = DateTime(
                widget.date.year,
                widget.date.month,
                widget.date.day,
                int.parse(staffAvailableHours.last.toString().split(':')[0]),
                int.parse(staffAvailableHours.last.toString().split(':')[2]));
          });
          _loadAppointments();
        }
      } else {
        print(response.reasonPhrase);
      }
    } catch (e) {
      DevLogger.log(e);
    }
    DevLogger.log("Start Time: ${staffShiftStartDate.toString()}");
    DevLogger.log("End Time: ${staffShiftEndDate.toString()}");

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Horaire de jour'.tr(context, listen: false),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22,
        ),
      ),
      contentPadding: EdgeInsets.only(top: 20),
      content: SizedBox(
        width:
            double.maxFinite, // Ensures the content takes up the maximum width
        height: 220,
        child: loading
            ? JumpingDots(
                color: MainColor,
                radius: 10,
                numberOfDots: 3,
                animationDuration: Duration(milliseconds: 200),
              )
            : DaySchedule(
                staffMemberId: widget.staffMemberId,
                staff: widget.staff,
                salon: widget.salon,
                appointments: _appointments,
                date: widget.date,
                scedule: widget.scedule,
                bookings: widget.bookings,
              ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(('Fermer').tr(context, listen: false)),
        ),
      ],
    );
  }
}

class DaySchedule extends StatelessWidget {
  final DayScheduleboom scedule;
  ServiceModel staff;
  final Salon salon;
  final int staffMemberId;
  final List<Reservation> bookings;

  final List<Appointment> appointments;
  DateTime date;

  DaySchedule({
    required this.appointments,
    required this.date,
    required this.scedule,
    required this.staff,
    required this.salon,
    required this.staffMemberId,
    required this.bookings,
  });

  @override
  Widget build(BuildContext context) {
    DateTime initialDisplayDateTime =
        DateTime(date.year, date.month, date.day, 13, 0);
    DevLogger.log(
        "We Got ${appointments.length} oppouintments:\n${appointments.toString()}");
    CalendarController _controller = CalendarController();
    return SfCalendar(
      view: CalendarView.timelineDay,
      controller: _controller,
      allowViewNavigation: false,
      allowAppointmentResize: true,
      initialDisplayDate: initialDisplayDateTime,
      minDate: date,
      maxDate: date.add(Duration(days: 1)),
      // headerDateFormat: DateFormat('MMM', context.read<SelectedLangProvider>().selectedLocale),
      headerStyle: CalendarHeaderStyle(
        textAlign: TextAlign.center,
        backgroundColor: MainColor,
        textStyle: TextStyle(
          fontSize: 18,
          fontStyle: FontStyle.normal,
          letterSpacing: 2,
          color: Color(0xFFff5eaea),
          fontWeight: FontWeight.w500,
        ),
      ),
      headerDateFormat:
          "MMMM", //DateFormat('MMM', context.read<SelectedLangProvider>().selectedLocale).format(date),

      // todayTextStyle: TextStyle(
      //   fontSize: 18,
      //   fontStyle: FontStyle.normal,
      //   letterSpacing: 2,
      //   color: Colors.red,
      //   fontWeight: FontWeight.w500,
      // ),

      allowDragAndDrop: true,
      timeRegionBuilder: _timeRegionBuilder,
      // timeRegionBuilder: (BuildContext context, details) {
      //   return Container(
      //     decoration: BoxDecoration(
      //       color: Colors.red.withOpacity(0.2), // Change color as needed
      //       borderRadius: BorderRadius.circular(5),
      //     ),
      //     child: Text('Unavailable'),
      //   );
      // },

      dataSource: _getCalendarDataSource(),
      timeSlotViewSettings: TimeSlotViewSettings(
        startHour: 7.0, //double.parse(scedule.startTime.hour.toString()),
        endHour: 24.0,
        // startHour: double.parse(scedule.startTime.hour.toString()),
        // endHour: double.parse(scedule.endTime.hour.toString()),
        timeInterval: Duration(minutes: 30),
        timeFormat: 'HH:mm',
        timeTextStyle: TextStyle(
          fontSize: 12,
        ),
      ),
      onTap: (calendarTapDetails) {
        DevLogger.log('Tapped on ${calendarTapDetails.date}');
        _showDialog(context, calendarTapDetails.date!);
      },
      // initialSelectedDate: date.copyWith(hour: 13, minute: 30), // Set the initial selected date
      selectionDecoration: BoxDecoration(
          color: Colors.transparent), // Disable selection visual feedback
      // appointmentBuilder: (context, details) {
      //   for (Appointment appointment in details.appointments) {
      //     if (appointment.subject.toLowerCase() == 'unavailable') {
      //       return Container(
      //         decoration: BoxDecoration(
      //           color: Colors.red.withOpacity(.6),
      //         ),
      //         child: Text(appointment.subject),
      //       );
      //     }
      //   }
      // },
      onViewChanged: (viewChangedDetails) {
        // Prevent view navigation
        if (viewChangedDetails.visibleDates.isNotEmpty &&
            viewChangedDetails.visibleDates[0] != DateTime.now()) {
          SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
            // Reset the view back to the initial date
            _controller.displayDate = date;
          });
        }
      },
    );
  }

  CalendarDataSource _getCalendarDataSource() {
    return _AppointmentDataSource(appointments);
  }

  bool isTimeOccupiedf(List<Appointment> appointments, DateTime date) {
    bool isOccupied = appointments.any((appointment) {
      bool condition = date.isAtSameMomentAs(appointment.startTime) ||
          (date.isAfter(appointment.startTime) &&
              date.isBefore(appointment.endTime));

      print('Checking appointment ${date}');
      print('Checking appointment ${appointment.startTime}');
      print('Checking appointment ${appointment.endTime}: $condition');
      return condition;
    });

    print('Time $date is occupied: $isOccupied');
    return isOccupied;
  }

  void _showDialog(BuildContext context, DateTime date) {
    // Check if there is any appointment at the selected time
    bool isTimeOccupied = isTimeOccupiedf(appointments, date);

    // if (bookings.isNotEmpty) {
    //   showDialog(
    //     context: context,
    //     builder: (context) {
    //       return Dialog(
    //         child: ConstrainedBox(
    //           constraints: BoxConstraints(
    //             maxHeight: MediaQuery.of(context).size.height * 0.8,
    //           ),
    //           child: SingleChildScrollView(
    //             child: Column(
    //               mainAxisAlignment: MainAxisAlignment.center,
    //               mainAxisSize: MainAxisSize.min,
    //               children: [
    //                 SizedBox(height: 20.0),
    //                 Text(
    //                   "Liste des réservations".tr(context, listen: false),
    //                 ),
    //                 SizedBox(height: 10.0),
    //                 ...bookings.where((booking) {
    //                   DevLogger.log("appointment date: ${date}");
    //                   DevLogger.log("booking date: ${booking.start_at}");
    //                   DevLogger.log(booking.start_at);
    //                   return true;
    //                 }).map(
    //                   (ress) {
    //                     return Column(
    //                       children: [
    //                         ReservationInfoCard(
    //                           reservation: ress,
    //                           expanded: true,
    //                           showTodayChip: false,
    //                           sallonName: salon.name,
    //                           serviceName: staff.title,
    //                         ),
    //                         Divider(height: 20),
    //                       ],
    //                     );
    //                   },
    //                 ),
    //               ],
    //             ),
    //           ),
    //         ), // Corrected parameter name
    //       );
    //     },
    //   );
    // } else if (isTimeOccupied) {
    if (isTimeOccupied) {
      // If the time is occupied, show an error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'.tr(context)),
            content: Text("L'heure sélectionnée est déjà occupée.".tr(context)),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('OK'.tr(context)),
              ),
            ],
          );
        },
      );
      // showDialog(
      //   context: context,
      //   builder: (BuildContext context) {
      //     return AlertDialog(
      //       title: Text('Error'),
      //       content: Text('The selected time is already occupied.'),
      //       actions: <Widget>[
      //         TextButton(
      //           onPressed: () {
      //             Navigator.of(context).pop();
      //           },
      //           child: Text('OK'),
      //         ),
      //       ],
      //     );
      //   },
      // );
    } else {
      // If the time is free, show the edit reservation dialog
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (BuildContext context) {
          return AnimatedContainer(
            duration: Duration(milliseconds: 300),
            height: MediaQuery.of(context).viewInsets.bottom > 0
                ? MediaQuery.of(context).size.height *
                    0.9 // Take 80% of screen height if keyboard is visible
                : MediaQuery.of(context).size.height *
                    0.6, // Take 40% of screen height if keyboard is not visible
            padding: EdgeInsets.all(8),
            child: EditReservationCalender(
                date: date, staff: staff, staffMemberId: staffMemberId),
          );
        },
      );
    }
  }

  Widget _timeRegionBuilder(BuildContext context, TimeRegionDetails details) {
    final DateTime time = details.date;

    if (time.hour > 0 && time.hour <= 6) {
      // Grey out the time regions from 16:00 to 22:00
      return Container(
        color: Colors.grey.withOpacity(0.5),
        width: 30,
        height: 30,
      );
    } else {
      // Other time regions are clickable
      return Container();
    }
  }
}

class _AppointmentDataSource extends CalendarDataSource {
  _AppointmentDataSource(List<Appointment> appointments) {
    // DevLogger.log("My Appounts: ${appointments.length} ${appointments.toString()}");
    this.appointments = appointments;
    // this.appointments = [
    //   Appointment(
    //     startTime: DateTime.now().add(Duration(hours: 8)),
    //     endTime: DateTime.now().add(Duration(hours: 9)),
    //     subject: 'Meeting 1',
    //     color: MainColor,
    //   ),
    //   Appointment(
    //     startTime: DateTime.now().add(Duration(hours: 10)),
    //     endTime: DateTime.now().add(Duration(hours: 11)),
    //     subject: 'Meeting 2',
    //     color: Colors.green,
    //   ),
    //   Appointment(
    //     startTime: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 9, 0),
    //     endTime: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 14, 0),
    //     subject: 'Unavailable',
    //     color: Colors.red,
    //   ),
    // ];
  }
}
 /* Appointment(
        startTime: DateTime.now().add(Duration(hours: 8)),
        endTime: DateTime.now().add(Duration(hours: 9)),
        subject: 'Meeting 1',
        color: MainColor,
      ),
      Appointment(
        startTime: DateTime.now().add(Duration(hours: 10)),
        endTime: DateTime.now().add(Duration(hours: 11)),
        subject: 'Meeting 2',
        color: Colors.green,
      ),
      Appointment(
        startTime: DateTime(DateTime.now().year, DateTime.now().month,
            DateTime.now().day, 9, 0),
        endTime: DateTime(DateTime.now().year, DateTime.now().month,
            DateTime.now().day, 14, 0),
        subject: 'Unavailable',
        color: Colors.red,
      ),*/