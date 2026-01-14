// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';

class CustomRichText extends StatelessWidget {
  CustomRichText(
      {this.value,
      this.textSpan,
      this.textColor,
      this.textSpanColor,
      this.onEnter,
      this.fontSize,
      this.onclick,
      context,
      key});

  String? value;
  String? textSpan;
  Color? textColor;
  Color? textSpanColor;
  double? fontSize;
  Widget? onEnter;
  BuildContext? context;
  Function()? onclick;
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextButton(
            onPressed: onclick,
            child: Text(
              "$value",
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: "Poppins", color: textColor),
            ),
          ),
          TextButton(
            onPressed: onclick,
            child: Text(
              "$textSpan",
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: "Poppins", color: textSpanColor),
            ),
          ),
        ],
      ),
    );
  }
}
