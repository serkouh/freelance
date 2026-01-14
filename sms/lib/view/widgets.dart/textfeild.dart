import 'package:flutter/material.dart';
import 'package:sms/view/constant/const_list.dart';

class InputStyles {
  static InputDecoration primaryInputDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: FontSizes.medium,
        fontWeight: FontWeight.w400,
        color: Colors.grey.shade600,
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(
          color: backgroundColor,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 28,
        color: backgroundColor,
      ),
    );
  }

  static InputDecoration secondaryInputOutlineDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: FontSizes.medium,
        fontWeight: FontWeight.w400,
        color: Colors.grey.shade600,
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(
          color: backgroundColor,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 28,
        color: backgroundColor,
      ),
    );
  }

  static InputDecoration cancelButton({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: FontSizes.medium,
        fontWeight: FontWeight.w400,
        color: Colors.grey.shade600,
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 20,
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Colors.red.shade900,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 28,
        color: Colors.red.shade900,
      ),
    );
  }
}

class FontSizes {
  static const double xSmall = 10.0;
  static const double small = 12.0;
  static const double medium = 14.0;
  static const double large = 16.0;
  static const double xLarge = 20.0;
  static const double x2Large = 24.0;
  static const double x3Large = 28.0;
  static const double x4Large = 32.0;
  static const double x5Large = 36.0;
  static const double x6Large = 40.0;
}
