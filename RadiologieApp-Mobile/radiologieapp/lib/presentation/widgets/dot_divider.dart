import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:flutter/material.dart';

class DotDivider extends StatelessWidget {
  const DotDivider({
    super.key,
    this.size = 3,
    this.color = AppColors.primaryBlack,
    this.spacing = 4,
  });

  final double size;
  final Color color;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: spacing),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
