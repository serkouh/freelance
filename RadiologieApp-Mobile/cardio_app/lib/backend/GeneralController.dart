import 'dart:convert';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GeneralController {
  void printKeyValuePairs(String jsonString) {
    Map<String, dynamic> decodedMap = json.decode(jsonString);
    decodedMap.forEach((key, value) {
      print('$key: $value');
    });
  }

  ErrorNotif(String title, String text, BuildContext context) {
    ElegantNotification.error(
      animationDuration: const Duration(milliseconds: 600),
      width: 360,
      position: Alignment.bottomCenter,
      animation: AnimationType.fromBottom,
      title: Text(title),
      description: Text(text),
      onDismiss: () {},
    ).show(context);
  }

  sucessNotif(String title, String text, BuildContext context) {
    ElegantNotification.success(
      animationDuration: const Duration(milliseconds: 600),
      width: 360,
      position: Alignment.bottomCenter,
      animation: AnimationType.fromBottom,
      title: Text(title),
      description: Text(text),
      onDismiss: () {},
    ).show(context);
  }

  String formatDates(String startDate, String endDate) {
    // Parse the start and end dates
    DateTime start = DateTime.parse(startDate);
    DateTime end = DateTime.parse(endDate);

    // Format the months in French abbreviation
    final months = [
      'janv.',
      'févr.',
      'mars',
      'avr.',
      'mai',
      'juin',
      'juil.',
      'août',
      'sept.',
      'oct.',
      'nov.',
      'déc.'
    ];

    // Format the date range
    String formattedStartDate = '${start.day} ${months[start.month - 1]}';
    String formattedEndDate = '${end.day} ${months[end.month - 1]}';

    return '$formattedStartDate - $formattedEndDate';
  }

  int calculateDateDifference(String dateString) {
    // Define the date format used in the dateString
    final DateFormat dateFormat = DateFormat('yyyy-MM-dd');

    // Parse the dateString to a DateTime object
    final DateTime inputDate = dateFormat.parse(dateString);

    // Get today's date
    final DateTime today = DateTime.now();

    // Calculate the difference in days
    final int differenceInDays = today.difference(inputDate).inDays;

    return differenceInDays;
  }
}

Widget buildUnavailableContent(String message) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      // Centered text message

      // Image asset with width of 100
      Image.asset(
        'assets/images/icons/9169253-Photoroom.png',
        width: 160,
      ),
      SizedBox(height: 16), // Space between text and image
      Text(
        message,
        style: TextStyle(fontSize: 16, color: Colors.black),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
