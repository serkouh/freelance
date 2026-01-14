import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';

Widget AddToCartButton({required String title, required Null Function() onPressed}) {
  return Container(
    child: ElevatedButton(
      style: ButtonStyle(
        padding: MaterialStateProperty.all(
            EdgeInsets.symmetric(vertical: 0, horizontal: 5)),
        foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
        backgroundColor: MaterialStateProperty.all<Color>(
          const Color.fromARGB(255, 237, 81, 7),
        ),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(32.0),
            ),
          ),
        ),
        minimumSize: MaterialStateProperty.all<Size>(
          const Size(100, 30),
        ),
      ),
      onPressed: onPressed,
      child: Text(
        "$title",
        style: TextStyle(
          fontFamily: "Poppins",
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    ),
  );
}
