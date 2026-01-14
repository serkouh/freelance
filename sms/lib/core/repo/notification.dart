import 'package:toasty_box/toasty_box.dart';
import 'package:toasty_box/toast_enums.dart';
import 'package:flutter/material.dart';

class ToastServices {
  // Show success toast
  static void showSuccess(BuildContext context, String message) {
    ToastService.showToast(
      context,
      isClosable: true,
      backgroundColor: Colors.green.shade500,
      shadowColor: Colors.green.shade200,
      length: ToastLength.medium,
      expandedHeight: 100,
      message: message,
      leading: const Icon(Icons.check_circle, color: Colors.white),
      slideCurve: Curves.elasticInOut,
      positionCurve: Curves.bounceOut,
      dismissDirection: DismissDirection.none,
    );
  }

  // Show error toast
  static void showError(BuildContext context, String message) {
    ToastService.showToast(
      context,
      isClosable: true,
      backgroundColor: Colors.red.shade500,
      shadowColor: Colors.red.shade200,
      length: ToastLength.medium,
      expandedHeight: 100,
      message: message,
      leading: const Icon(Icons.error, color: Colors.white),
      slideCurve: Curves.elasticInOut,
      positionCurve: Curves.bounceOut,
      dismissDirection: DismissDirection.none,
    );
  }

  // Show notification toast
  static void showNotification(BuildContext context, String message) {
    ToastService.showToast(
      context,
      isClosable: true,
      backgroundColor: Colors.teal.shade500,
      shadowColor: Colors.teal.shade200,
      length: ToastLength.medium,
      expandedHeight: 100,
      message: message,
      leading: const Icon(Icons.notifications, color: Colors.white),
      slideCurve: Curves.elasticInOut,
      positionCurve: Curves.bounceOut,
      dismissDirection: DismissDirection.none,
    );
  }

  // Show custom toast
  static void showCustomToast(
    BuildContext context, {
    required String message,
    required Color backgroundColor,
    required Color shadowColor,
    required Icon icon,
    TextStyle? messageStyle,
  }) {
    ToastService.showToast(
      context,
      isClosable: true,
      backgroundColor: backgroundColor,
      shadowColor: shadowColor,
      length: ToastLength.medium,
      expandedHeight: 100,
      message: message,
      messageStyle: messageStyle ?? TextStyle(fontSize: 18),
      leading: icon,
      slideCurve: Curves.elasticInOut,
      positionCurve: Curves.bounceOut,
      dismissDirection: DismissDirection.none,
    );
  }
}
