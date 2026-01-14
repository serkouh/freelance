import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/material.dart';

class CustomBadge extends StatelessWidget {
  const CustomBadge({
    super.key,
    required this.text,
    this.color = AppColors.primaryGreen,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    this.borderRadius = 999,
    this.textStyle = const TextStyle(
        color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
    this.icon,
    this.iconColor = Colors.white,
    this.iconSize = FontSizes.sm,
  });

  final String text;
  final Color color;
  final EdgeInsets padding;
  final double borderRadius;
  final TextStyle textStyle;
  final IconData? icon;
  final Color iconColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: iconColor,
              size: iconSize,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: textStyle,
          ),
        ],
      ),
    );
  }
}
