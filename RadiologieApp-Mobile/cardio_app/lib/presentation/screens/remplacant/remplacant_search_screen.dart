import 'dart:convert';

import 'package:radiologieapp/backend/OffersController.dart';
import 'package:radiologieapp/config/Constent/Varaibales.dart';
import 'package:radiologieapp/presentation/widgets/bottom_cabinet_sheet.dart';
import 'package:radiologieapp/presentation/widgets/map_view.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RemplacantSearchScreen extends StatefulWidget {
  const RemplacantSearchScreen({super.key});

  @override
  State<RemplacantSearchScreen> createState() => _RemplacantSearchScreenState();
}

class _RemplacantSearchScreenState extends State<RemplacantSearchScreen> {
  /*List<Job> jobs = [];

  @override
  void initState() {
    super.initState();
    fetchJobs(); // Start fetching jobs when the widget initializes
  }

  Future<void> fetchJobs() async {
    try {
      final response = await http.get(Uri.parse('$apiurl/Offre/Jobs'));

      if (response.statusCode == 200) {
        final List<dynamic> jobsData = json.decode(response.body)['data'];
        setState(() {
          jobs = jobsData.map((job) => Job.fromJson(job)).toList();
        });
        print('Jobs fetched: ${jobs.length}');
      } else {
        throw Exception('Failed to load jobs');
      }
    } catch (e) {
      print('Error fetching jobs: $e');
    }
  }*/

  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(
      children: [
        MapView(),
        BottomCabinetSheet(),
      ],
    ));
  }
}
