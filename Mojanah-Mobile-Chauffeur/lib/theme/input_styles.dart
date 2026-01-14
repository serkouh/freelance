import 'package:flutter/material.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/font_sizes.dart';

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
          color: AppColors.primaryGreenDark,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 28,
        color: AppColors.primaryGreenDark,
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
          color: AppColors.primaryGreenDark,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      prefixIcon: Icon(
        prefixIcon,
        size: 28,
        color: AppColors.primaryGreenDark,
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
