import 'package:flutter/material.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class AppTheme {
  static ThemeData defaultTheme() => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: MainColor,
        ),
        primarySwatch: MaterialColor(
          MainColor.value,
          <int, Color>{
            50: MainColor.withOpacity(0.1),
            100: MainColor.withOpacity(0.2),
            200: MainColor.withOpacity(0.3),
            300: MainColor.withOpacity(0.4),
            400: MainColor.withOpacity(0.5),
            500: MainColor.withOpacity(0.6),
            600: MainColor.withOpacity(0.7),
            700: MainColor.withOpacity(0.8),
            800: MainColor.withOpacity(0.9),
            900: MainColor.withOpacity(1),
          },
        ),
        fontFamily: 'Montserrat',
        useMaterial3: false,
        primaryColor: MainColor,
        // accentColor: MainColor,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          color: MainColor,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.white),
          // textTheme: TextTheme(
          //   headline6: TextStyle(
          //     color: Colors.white,
          //     fontSize: 20.0,
          //     fontWeight: FontWeight.bold,
          //   ),
          // ),
        ),
        textTheme: TextTheme(
          headline1: TextStyle(
            color: Colors.black,
            fontSize: 24.0,
            fontWeight: FontWeight.bold,
          ),
          headline2: TextStyle(
            color: Colors.black,
            fontSize: 22.0,
            fontWeight: FontWeight.bold,
          ),
          headline3: TextStyle(
            color: Colors.black,
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
          headline4: TextStyle(
            color: Colors.black,
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          ),
          headline5: TextStyle(
            color: Colors.black,
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
          ),
          headline6: TextStyle(
            color: Colors.black,
            fontSize: 14.0,
            fontWeight: FontWeight.bold,
          ),
          bodyText1: TextStyle(
            color: Colors.black,
            fontSize: 14.0,
          ),
          bodyText2: TextStyle(
            color: Colors.grey,
            fontSize: 14.0,
          ),
        ),
        buttonTheme: ButtonThemeData(
          buttonColor: MainColor,
          textTheme: ButtonTextTheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderSide: BorderSide(color: MainColor),
            borderRadius: BorderRadius.circular(8.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: MainColor, width: 2.0),
            borderRadius: BorderRadius.circular(8.0),
          ),
          labelStyle: TextStyle(color: MainColor),
          hintStyle: TextStyle(color: Colors.grey),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            disabledBackgroundColor: MainColor.withOpacity(0.65),
            backgroundColor: MainColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            // primary: MainColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            side: BorderSide(color: MainColor),
          ),
        ),
        iconTheme: IconThemeData(color: MainColor),
        tabBarTheme: TabBarTheme(
          labelColor: MainColor,
          unselectedLabelColor: Colors.grey,
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: MainColor,
        ),
      );

  // ThemeData(
  //       primarySwatch: MaterialColor(
  //         MainColor.value,
  //         <int, Color>{
  //           50: MainColor.withOpacity(0.1),
  //           100: MainColor.withOpacity(0.2),
  //           200: MainColor.withOpacity(0.3),
  //           300: MainColor.withOpacity(0.4),
  //           400: MainColor.withOpacity(0.5),
  //           500: MainColor.withOpacity(0.6),
  //           600: MainColor.withOpacity(0.7),
  //           700: MainColor.withOpacity(0.8),
  //           800: MainColor.withOpacity(0.9),
  //           900: MainColor.withOpacity(1),
  //         },
  //       ),
  //       useMaterial3: false,
  //       elevatedButtonTheme: ElevatedButtonThemeData(
  //         style: ButtonStyle(
  //           backgroundColor: MaterialStateProperty.resolveWith<Color>(
  //             (Set<MaterialState> states) {
  //               if (states.contains(MaterialState.pressed) || states.contains(MaterialState.hovered))
  //                 return Color.fromARGB(255, 1, 51, 85);
  //               else
  //                 return Color(0xFF005187);
  //             },
  //           ),
  //         ),
  //       ),
  //     );
}
