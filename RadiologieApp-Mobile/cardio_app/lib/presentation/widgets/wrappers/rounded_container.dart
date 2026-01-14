import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:flutter/material.dart';

class RoundedContainer extends StatelessWidget {
  const RoundedContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 20,
    ),
    this.onTap,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: Paddings.base,
        ),
        padding: padding,
        decoration: const BoxDecoration(
          color: AppColors.primaryWhite,
          borderRadius: BorderRadius.all(Radius.circular(16)),
          border: Border(
            bottom: BorderSide(
              color: AppColors.primaryGray,
              width: 1,
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}
