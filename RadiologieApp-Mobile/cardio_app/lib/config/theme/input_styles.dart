import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:flutter/material.dart';

class InputStyles {
  static InputDecoration primaryInputDecoration({
    required String hintText,
    double? paddingLeft,
    double? paddingRight,
    double? paddingTop,
    double? paddingBottom,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: FontSizes.base,
        fontWeight: FontWeight.w400,
        color: Colors.grey.shade600,
      ),
      contentPadding: EdgeInsets.only(
        left: paddingLeft ?? Paddings.base,
        right: paddingRight ?? Paddings.base,
        top: paddingTop ?? Paddings.base,
        bottom: paddingBottom ?? Paddings.base,
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(
          color: AppColors.primaryBlack,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
    );
  }
}
