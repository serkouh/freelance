import 'package:flutter/material.dart';

import '../utils/colors.dart';
import '../utils/styles.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final String? hintText;
  final EdgeInsetsGeometry? padding;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  const CustomTextField({
    Key? key,
    required this.label,
    this.hintText,
    this.padding,
    this.prefixIcon,
    this.suffixIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Style.regularLightNotifications,
          ),
          TextFormField(
            cursorColor: MyColors.darkGray,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: Style.regularLightBodyText,
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              border: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: MyColors.darkGray,
                ),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: MyColors.darkGray,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: MyColors.darkGray,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
