import 'dart:convert';

import 'package:radiologieapp/backend/GeneralController.dart';
import 'package:radiologieapp/backend/postulation.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/appointment_card.dart';
import 'package:radiologieapp/presentation/widgets/calendar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RemplacantAgendaScreen extends StatefulWidget {
  const RemplacantAgendaScreen({Key? key}) : super(key: key);

  @override
  _RemplacantAgendaScreenState createState() => _RemplacantAgendaScreenState();
}

class _RemplacantAgendaScreenState extends State<RemplacantAgendaScreen> {
  List<JobApplication> _jobApplications = [];
  List<JobApplication> FilteredJobs = [];
  Future<void> fetchJobs() async {
    print("waaaaaaaaaaaaaaaa");
    try {
      final response =
          await http.get(Uri.parse('$apiurl/Postulation/Postulations'));

      if (response.statusCode == 200) {
        final List<dynamic> jobsData = json.decode(response.body)['data'];
        setState(() {
          _jobApplications =
              jobsData.map((job) => JobApplication.fromJson(job)).toList();
        });
        filterjobs();
        print('Jobs postulations fetched: ${_jobApplications.length}');
      } else {
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      print('Error fetching jobs 2 : $e');
    }
  }

  filterjobs() {
    /*  FilteredJobs = _jobApplications
        .where((element) => element.status == "Accepter")
        .toList();*/
    FilteredJobs = _jobApplications;
    setState(() {});
  }

  String startdate = '';
  String enddate = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchJobs();
  }

  filterAppointments() {
    print("aaaaaaaaaaaaaaaaaaaaaaa");
    if (enddate != '' && startdate != '') {
      DateTime selectedStartDate = DateTime.parse(startdate);
      DateTime selectedEndDate = DateTime.parse(enddate);
      setState(() {
        FilteredJobs = _jobApplications
            .where((appointment) =>
                appointment.job.startDate.isAfter(selectedStartDate) &&
                appointment.job.endDate.isBefore(selectedEndDate))
            .toList();
      });
    } else {
      FilteredJobs = _jobApplications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            _dateRangeSelector(),
            ..._appointmentsGroup(
              title: 'Avril 3030',
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _appointmentsGroup({
    required String title,
  }) {
    List<Widget> jobCards = [];
    for (int index = 0; index < FilteredJobs.length; index++) {
      jobCards.add(
        Column(
          children: [
            SizedBox(
              height: Spacing.extra,
            ),
            RempAppointmentCard(
              application: FilteredJobs[index],
            ),
            if (index == FilteredJobs.length - 1)
              SizedBox(
                height: Spacing.extraLarge,
              ),
          ],
        ),
      );
    }
    if (jobCards.length > 0) {
      return jobCards;
    } else {
      return [
        buildUnavailableContent(
            "Aucune candidature n'est actuellement disponible.")
      ];
    }
  }

  Widget _dateRangeSelector() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Paddings.large,
      ),
      child: Calendar(enddate: (value) {
        setState(() {
          enddate = value;
        });
        filterAppointments();
      }, startdate: (value) {
        setState(() {
          startdate = value;
        });
        filterAppointments();
      }),
    );
  }
}

/*import 'dart:convert';

import 'package:radiologieapp/backend/postulation.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/appointment_card.dart';
import 'package:radiologieapp/presentation/widgets/calendar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RemplacantAgendaScreen extends StatefulWidget {
  const RemplacantAgendaScreen({Key? key}) : super(key: key);

  @override
  _RemplacantAgendaScreenState createState() => _RemplacantAgendaScreenState();
}

class _RemplacantAgendaScreenState extends State<RemplacantAgendaScreen> {
  List<JobApplication> _jobApplications = [];
  List<JobApplication> FilteredJobs = [];
  Future<void> fetchJobs() async {
    print("waaaaaaaaaaaaaaaa");
    try {
      final response =
          await http.get(Uri.parse('$apiurl/Postulation/Postulations'));

      if (response.statusCode == 200) {
        final List<dynamic> jobsData = json.decode(response.body)['data'];
        setState(() {
          _jobApplications =
              jobsData.map((job) => JobApplication.fromJson(job)).toList();
        });
        filterjobs();
        print('Jobs postulations fetched: ${_jobApplications.length}');
      } else {
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      print('Error fetching jobs: $e');
    }
  }

  filterjobs() {
    /*  FilteredJobs = _jobApplications
        .where((element) => element.status == "Accepter")
        .toList();*/
    FilteredJobs = _jobApplications;
    setState(() {});
  }

  String startdate = '';
  String enddate = '';
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            _dateRangeSelector(),
            _appointments(),
          ],
        ),
      ),
    );
  }

  Widget _appointments() {
    return Column(
      children: [
        _appointmentsGroup(
          title: 'Avril 2025',
        ),
        /*  SizedBox(
          height: Spacing.extraLarge,
        ),
        _appointmentsGroup(
          title: 'Mai 2024',
        ),
        SizedBox(
          height: Spacing.extraLarge,
        ),*/
      ],
    );
  }

  Widget _appointmentsGroup({
    required String title,
  }) {
    return Container(
        padding: EdgeInsets.symmetric(
          horizontal: Paddings.base,
        ),
        child: ListView.builder(
            itemCount: FilteredJobs.length,
            itemBuilder: (context, index) {
              return Column(
                children: [
                  SizedBox(
                    height: Spacing.extra,
                  ),
                  RempAppointmentCard(
                    application: FilteredJobs[index],
                  ),
                  if (index == FilteredJobs.length - 1)
                    SizedBox(
                      height: Spacing.extraLarge,
                    ),
                ],
              );
            }));
  }

  Widget _dateRangeSelector() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Paddings.large,
      ),
      child: Calendar(enddate: (value) {
        setState(() {
          enddate = value;
        });
      }, startdate: (value) {
        setState(() {
          startdate = value;
        });
      }),
    );
  }
}
*/