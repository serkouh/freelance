import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:flutter/material.dart';

class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    super.key,
    required this.title,
    required this.isSelected,
    required this.icon,
    this.color = AppColors.primaryGreen,
    this.onTapped,
  });

  final String title;
  final bool isSelected;
  final IconData icon;
  final Color color;
  final VoidCallback? onTapped;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTapped,
      child: Container(
        width: double.infinity,
        height: 74,
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.08) : null,
          border: Border.all(
            color: isSelected ? color : AppColors.primaryGray,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? color : Colors.black54,
              ),
              SizedBox(width: Spacing.base),
              Text(
                title,
                style: TextStyle(
                  fontSize: FontSizes.lg,
                  color: isSelected ? color : Colors.black54,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
