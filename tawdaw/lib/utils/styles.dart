import 'colors.dart';
import 'package:flutter/material.dart';

class Style {
  static TextStyle boldEmphasize = TextStyle(
    color: MyColors.mainBlue,
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
  );

  static TextStyle regularLightSubTitle = TextStyle(
    color: MyColors.jade,
    fontSize: 20.0,
  );

  static TextStyle regularLightBodyText = TextStyle(
    color: MyColors.jade,
    fontSize: 16.0,
  );

  static TextStyle regularLightNotifications = TextStyle(
    color: MyColors.darkGray,
    fontSize: 12.0,
  );

  static TextStyle boldH2 = TextStyle(
    color: MyColors.mainBlue,
    fontSize: 24.0,
    fontWeight: FontWeight.bold,
  );

  static TextStyle lightButton = const TextStyle(
    color: Colors.white,
    fontSize: 14.0,
    decoration: TextDecoration.none,
  );

  static TextStyle outSideStyle = TextStyle(
      fontFamily: "Poppins",
      fontWeight: FontWeight.w500,
      fontSize: 15.0,
      color: MyColors.darkGray);
  static TextStyle daysNumstyle = TextStyle(
    fontFamily: "Poppins",
    fontWeight: FontWeight.w500,
    fontSize: 15.0,
    color: const Color.fromARGB(255, 63, 58, 58),
  );
  static TextStyle selectedTextStyle = TextStyle(
    fontFamily: "Poppins",
    fontWeight: FontWeight.w500,
    fontSize: 15.0,
    color: const Color.fromARGB(255, 255, 255, 255),
  );
  static TextStyle daysWeekstyle = TextStyle(
      fontFamily: "Poppins",
      fontWeight: FontWeight.w500,
      fontSize: 12.0,
      color: MyColors.whitePink);
}
