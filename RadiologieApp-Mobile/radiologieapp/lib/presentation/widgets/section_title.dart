import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.placeholder,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12.0),
    this.arrowBtnPressed,
    this.titleSize = FontSizes.xl,
  });

  final String title;
  final String? placeholder;
  final void Function()? onTap;
  final EdgeInsets padding;
  final void Function()? arrowBtnPressed;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: titleSize,
              fontWeight: FontWeight.bold,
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
          if (arrowBtnPressed != null)
            GestureDetector(
              onTap: arrowBtnPressed,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Remix.arrow_right_line,
                  color: AppColors.primaryBlack,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
