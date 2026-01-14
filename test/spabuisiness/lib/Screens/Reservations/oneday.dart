import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/Screens/Reservations/Calender.dart';
import 'package:spabuisiness/Screens/Reservations/edit_reservation_calender.dart';
import 'package:spabuisiness/Screens/Services/serviceModel.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class DayScheduleDialog extends StatefulWidget {
  ServiceModel staff;

  final DayScheduleboom scedule;
  final List<Appointment> appointments;
  DateTime date;
  DayScheduleDialog(
      {required this.appointments,
      required this.scedule,
      required this.staff,
      required this.date});
  @override
  _DayScheduleDialogState createState() => _DayScheduleDialogState();
}

class _DayScheduleDialogState extends State<DayScheduleDialog> {
  late List<Appointment> _appointments;
  late SharedPreferences _prefs;
  String selectedLanguage = '';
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
    _loadAppointments();
    _loadLanguage();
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
      startTime: DateTime(widget.date.year, widget.date.month, widget.date.day),
      endTime: startTime,
      subject: 'Unavailable',
      color: const Color.fromARGB(
          255, 197, 45, 34), // You can adjust the color as needed
    );

    Appointment unavailableEnd = Appointment(
      startTime: endTime,
      endTime: DateTime(widget.date.year, widget.date.month, widget.date.day)
          .add(Duration(days: 1)),
      subject: 'Unavailable',
      color: const Color.fromARGB(
          255, 197, 45, 34), // You can adjust the color as needed
    );

    // Add "unavailable" appointments to the list
    _appointments.add(unavailableStart);
    _appointments.add(unavailableEnd);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(translate('Day Schedule')),
      content: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: 200,
        child: DaySchedule(
            staff: widget.staff,
            appointments: _appointments,
            date: widget.date,
            scedule: widget.scedule),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(translate('Close')),
        ),
      ],
    );
  }
}

class DaySchedule extends StatelessWidget {
  final DayScheduleboom scedule;
  ServiceModel staff;

  final List<Appointment> appointments;
  DateTime date;

  DaySchedule(
      {required this.appointments,
      required this.date,
      required this.scedule,
      required this.staff});

  @override
  Widget build(BuildContext context) {
    DateTime initialDisplayDateTime =
        DateTime(date.year, date.month, date.day, 13, 0);

    CalendarController _controller = CalendarController();
    return SfCalendar(
      view: CalendarView.timelineDay,
      controller: _controller,
      allowViewNavigation: false,
      allowAppointmentResize: true,
      initialDisplayDate: initialDisplayDateTime,

      minDate: date,
      maxDate: date.add(Duration(days: 1)),
      allowDragAndDrop: true,
      timeRegionBuilder: _timeRegionBuilder,
      dataSource: _getCalendarDataSource(),
      timeSlotViewSettings: TimeSlotViewSettings(
        startHour: double.parse(scedule.startTime.hour.toString()),
        endHour: double.parse(scedule.endTime.hour.toString()),
        timeInterval: Duration(minutes: 30),
        timeTextStyle: TextStyle(fontSize: 12),
      ),
      onTap: (calendarTapDetails) {
        _showDialog(context, calendarTapDetails.date!);
      },
      initialSelectedDate: DateTime.now(), // Set the initial selected date
      selectionDecoration: BoxDecoration(
          color: Colors.transparent), // Disable selection visual feedback
      onViewChanged: (viewChangedDetails) {
        // Prevent view navigation
        if (viewChangedDetails.visibleDates.isNotEmpty &&
            viewChangedDetails.visibleDates[0] != DateTime.now()) {
          SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
            // Reset the view back to the initial date
            _controller.displayDate = DateTime.now();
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

    if (isTimeOccupied) {
      // If the time is occupied, show an error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('The selected time is already occupied.'),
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
            child: EditReservationCalender(date: date, staff: staff),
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
    this.appointments = appointments;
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