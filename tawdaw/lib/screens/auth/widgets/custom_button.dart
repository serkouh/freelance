// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  CustomButton({
    this.value,
    this.height,
    this.color,
    this.onclick,
    this.borderColor,
    this.textColor,
    this.fontSize,
    context,
  });

  String? value;
  Color? color;
  Color? borderColor;
  double? height;

  Function()? onclick;

  Color? textColor;
  double? fontSize;

  BuildContext? context;

  @override
  Widget build(BuildContext context) {
    return TextButton(
        onPressed: onclick,
        child: Container(
          height: height ?? 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            color: color,
            border: Border.all(color: borderColor ?? Colors.transparent),
          ),
          child: Text(
            "$value",
            style: TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w500,
              fontSize: fontSize ?? 12,
              color: Colors.white,
            ),
          ),
        ));
  }
}
