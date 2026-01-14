import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:flutter/material.dart';

class TextFieldUI extends StatelessWidget {
  const TextFieldUI({
    super.key,
    required this.hintText,
    required this.GetValue,
    this.icon,
    this.totalLines = 1,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.controller,
    this.keyboardType = TextInputType.text,
  });

  final String hintText;
  final IconData? icon;
  final int totalLines;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final Function(String) GetValue;
  final TextInputType keyboardType;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: totalLines,
          decoration: InputStyles.primaryInputDecoration(
            hintText: hintText,
          ).copyWith(
            prefixIcon: icon != null ? Icon(icon) : null,
          ),
          onChanged: (value) {
            GetValue(value);
          },
        ),
        if (suffixIcon != null)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: SizedBox(
              child: IconButton(
                style: const ButtonStyle(splashFactory: NoSplash.splashFactory),
                icon: Icon(suffixIcon),
                onPressed: onSuffixIconPressed,
              ),
            ),
          ),
      ],
    );
  }
}
