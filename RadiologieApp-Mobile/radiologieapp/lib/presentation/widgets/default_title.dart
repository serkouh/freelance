import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:remixicon/remixicon.dart';

class DefaultTitle extends StatelessWidget {
  DefaultTitle({
    super.key,
    required this.title,
    this.placeholder,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.iconBtnPressed,
    this.titleSize = FontSizes.xl,
    this.icon,
    this.edit = true,
  });

  final String title;
  final String? placeholder;
  final void Function()? onTap;
  final EdgeInsets padding;
  final VoidCallback? iconBtnPressed;
  final double titleSize;
  final IconData? icon;
  bool? edit;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style:
                  TextStyle(fontSize: titleSize, fontWeight: FontWeight.bold),
            ),
          ),
          if (onTap != null)
            GestureDetector(
              onTap: onTap,
              child: Text(
                placeholder ?? 'See all',
                style: const TextStyle(
                  color: AppColors.primaryBlack,
                  fontSize: FontSizes.sm,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          if (iconBtnPressed != null && edit == true)
            GestureDetector(
              onTap: iconBtnPressed,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.primaryGray,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon ?? Remix.arrow_right_line,
                  color: AppColors.primaryBlack,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
