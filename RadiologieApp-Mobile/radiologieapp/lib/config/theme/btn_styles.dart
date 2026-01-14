import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/material.dart';

class BtnStyle {
  static ButtonStyle primaryBtn({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
    double? fontSize,
    Color backgroundColor = AppColors.primaryGreen,
  }) {
    return ButtonStyle(
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(
          vertical: paddingY ?? 16,
          horizontal: paddingX ?? 16,
        ),
      ),
      overlayColor: MaterialStateProperty.all(
        AppColors.primaryWhite.withOpacity(0.1),
      ),
      backgroundColor: MaterialStateProperty.all(
        backgroundColor.withOpacity(1),
      ),
      foregroundColor: MaterialStateProperty.all(
        Colors.white,
      ),
      textStyle: MaterialStateProperty.all(
        TextStyle(
          fontSize: fontSize ?? FontSizes.base,
          fontWeight: FontWeight.w500,
        ),
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 10),
        ),
      ),
    );
  }

  static ButtonStyle secondaryBtn({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
    double? fontSize,
  }) {
    return ButtonStyle(
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(
          vertical: paddingY ?? 16,
          horizontal: paddingX ?? 16,
        ),
      ),
      overlayColor: MaterialStateProperty.all(
        AppColors.primaryBlack.withOpacity(0.1),
      ),
      backgroundColor:
          MaterialStateProperty.all(Colors.grey.shade200.withOpacity(1)),
      foregroundColor: MaterialStateProperty.all(
        AppColors.primaryBlack,
      ),
      textStyle: MaterialStateProperty.all(
        TextStyle(
          fontSize: fontSize ?? FontSizes.base,
          fontWeight: FontWeight.w500,
        ),
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 10),
        ),
      ),
    );
  }

  static ButtonStyle ghostBtn({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
    double? fontSize,
  }) {
    return ButtonStyle(
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(
          vertical: paddingY ?? 16,
          horizontal: paddingX ?? 16,
        ),
      ),
      overlayColor: MaterialStateProperty.all(
        AppColors.primaryBlack.withOpacity(0.1),
      ),
      backgroundColor: MaterialStateProperty.all(Colors.transparent),
      foregroundColor: MaterialStateProperty.all(
        AppColors.primaryBlack,
      ),
      textStyle: MaterialStateProperty.all(
        TextStyle(
          fontSize: fontSize ?? FontSizes.base,
          fontWeight: FontWeight.w500,
        ),
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 10),
        ),
      ),
    );
  }
}
