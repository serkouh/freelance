import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class CustomChip extends StatelessWidget {
  const CustomChip({
    super.key,
    this.color = const Color(0xFFECECEC),
    required this.onPressed,
    this.icon,
    required this.text,
    this.dropdownIcon = true,
  });

  final Color color;
  final VoidCallback onPressed;
  final IconData? icon;
  final String text;
  final bool dropdownIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
      ),
      clipBehavior: Clip.antiAlias,
      child: MaterialButton(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        color: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minWidth: 0,
        onPressed: () {
          onPressed();
        },
        child: Row(
          children: [
            if (icon != null)
              Icon(
                icon,
                size: FontSizes.lg,
                color: AppColors.primaryBlack,
              ),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(
                fontSize: FontSizes.base,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryBlack,
              ),
            ),
            if (dropdownIcon) ...[
              const SizedBox(width: 8),
              const Icon(
                Remix.arrow_down_s_line,
                size: FontSizes.lg,
                color: AppColors.primaryBlack,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
