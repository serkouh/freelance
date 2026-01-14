// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';

class CustomRichText extends StatelessWidget {
  CustomRichText({
    this.value,
    this.textSpan,
    this.textColor,
    this.textSpanColor,
    this.onEnter,
    this.fontSize,
    this.onclick,
    context,
  });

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
      margin: EdgeInsets.only(right: textSpan == " Subscribe" ? 0 : 30),
      child: Row(
        mainAxisAlignment: textSpan == " Subscribe"
            ? MainAxisAlignment.center
            : MainAxisAlignment.end,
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
        ],
      ),
    );
  }
}
