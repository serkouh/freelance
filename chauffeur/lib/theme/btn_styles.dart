import 'package:flutter/material.dart';
import 'package:chauffeur/theme/app_colors.dart';

class BtnStyles {
  static ButtonStyle primaryBtn({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
  }) {
    return ButtonStyle(
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 16, horizontal: paddingX ?? 16),
      ),
      backgroundColor: MaterialStateProperty.all(AppColors.primaryGreenDark),
      foregroundColor: MaterialStateProperty.all(
        Colors.white,
      ),
      textStyle: MaterialStateProperty.all(
        const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 999),
        ),
      ),
    );
  }

  static ButtonStyle greybutton({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
  }) {
    return ButtonStyle(
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 16, horizontal: paddingX ?? 16),
      ),
      backgroundColor:
          MaterialStateProperty.all(const Color.fromARGB(255, 154, 154, 154)),
      foregroundColor: MaterialStateProperty.all(
        Colors.white,
      ),
      textStyle: MaterialStateProperty.all(
        const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 999),
        ),
      ),
    );
  }

  // ghost button
  static ButtonStyle ghostBtn(
      {double? paddingX, double? paddingY, double? borderRadius}) {
    return ButtonStyle(
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 16, horizontal: paddingX ?? 16),
      ),
      backgroundColor: MaterialStateProperty.all(Colors.grey.shade100),
      foregroundColor: MaterialStateProperty.all(
        Colors.black87,
      ),
      overlayColor: MaterialStateColor.resolveWith((states) {
        return Colors.grey.shade200;
      }),
      textStyle: MaterialStateProperty.all(
        const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 999),
        ),
      ),
    );
  }

  static ButtonStyle btnDanger({
    double? paddingX,
    double? paddingY,
    double? borderRadius,
  }) {
    return ButtonStyle(
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 8, horizontal: paddingX ?? 8),
      ),
      backgroundColor: MaterialStateProperty.all(Colors.red.shade900),
      foregroundColor: MaterialStateProperty.all(
        Colors.white,
      ),
      textStyle: MaterialStateProperty.all(
        const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 999),
        ),
      ),
    );
  }

  static ButtonStyle iconBtn({double? paddingX, double? paddingY}) {
    return ButtonStyle(
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(
            vertical: paddingY ?? 16, horizontal: paddingX ?? 16),
      ),
      backgroundColor: MaterialStateProperty.all(Colors.grey.shade100),
      foregroundColor: MaterialStateProperty.all(
        Colors.black87,
      ),
      overlayColor: MaterialStateColor.resolveWith((states) {
        return Colors.grey.shade200;
      }),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
