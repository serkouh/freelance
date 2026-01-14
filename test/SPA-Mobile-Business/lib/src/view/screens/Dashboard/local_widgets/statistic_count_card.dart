import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spabuisiness/src/services/api/statistics_service.dart';
import 'package:spabuisiness/src/services/http-client.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/src/view/screens/Dashboard/local_widgets/cards.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class StatisticCountCard extends StatefulWidget {
  const StatisticCountCard({super.key});

  @override
  State<StatisticCountCard> createState() => _StatisticCountCardState();
}

class _StatisticCountCardState extends State<StatisticCountCard> {
  String value1 = '0';
  String value2 = '0';
  String value3 = '0';
  String value4 = '0';

  bool loading = true;

  Future<void> GetMainData() async {
    try {
      final data = await StatisticsService().getResourcesStatisticsData();
      value1 = data['bookingCount'].toString();
      value2 = data['salonCount'].toString();
      value3 = data['clientCount'].toString();
      value4 = data['serviceCount'].toString();
    } catch (error) {
      print('Error: $error');
    }
    setState(() {
      loading = false;
    });
  }

  // late SharedPreferences _prefs;
  // String selectedLanguage = '';
  // Future<void> _loadLanguage() async {
  //   _prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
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
  void initState() {
    super.initState();
    // _loadLanguage();
    GetMainData();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: IntrinsicHeight(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AnimatedCard(
              imagePath:
                  'lib/assets/asdfghjk.png', // Replace with your image asset path
              value: value1,
              label: ('Total des réservations').tr(context),
            ),
            AnimatedCard(
              imagePath:
                  'lib/assets/Screenshot 2024-03-11 101457-Photoroom.png', // Replace with your image asset path
              value: value2,
              label: ('Total des salons').tr(context),
            ),
            AnimatedCard(
              imagePath:
                  'lib/assets/6155818-Photoroom.png', // Replace with your image asset path
              value: value3,
              label: ('Total des clients').tr(context),
            ),
            AnimatedCard(
              imagePath:
                  'lib/assets/Screenshot 2024-03-11 102144-Photoroom.png', // Replace with your image asset path
              value: value4,
              label: ("Total des services").tr(context),
            ),
          ].map((e) => Expanded(child: e)).toList(),
        ),
      ),
    );
  }
}
