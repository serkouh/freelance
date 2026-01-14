import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/colors.dart';
import '../utils/styles.dart';

class ReusableButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPress;
  final Color? color;

  const ReusableButton({Key? key, required this.title, this.onPress, this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ButtonStyle(
        padding: MaterialStateProperty.all(EdgeInsets.zero),
        foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
        backgroundColor: MaterialStateProperty.all<Color>(
          color ?? const Color.fromARGB(255, 21, 42, 174),
        ),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(32.0),
            ),
          ),
        ),
        minimumSize: MaterialStateProperty.all<Size>(
          const Size(double.infinity, 50),
        ),
      ),
      onPressed: onPress,
      child: Text(
        title.tr,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: "Poppins",
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
