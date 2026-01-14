import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:flutter/material.dart';

class IconButtonUI extends StatelessWidget {
  const IconButtonUI({
    super.key,
    required this.icon,
    this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(AppColors.primaryGray),
        padding: MaterialStateProperty.all(EdgeInsets.all(Paddings.sm)),
      ),
      icon: Icon(
        icon,
        size: FontSizes.xl2,
      ),
      onPressed: onPressed,
    );
  }
}
