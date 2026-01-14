import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DefaultButton extends StatelessWidget {
  const DefaultButton({
    super.key,
    this.onPressed,
    required this.text,
    this.borderRadius = 10,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    this.color = AppColors.primaryGreen,
    this.textColor = AppColors.primaryWhite,
    this.valid = true,
    this.width = double.infinity,
    this.icon,
  });

  final VoidCallback? onPressed;
  final String text;
  final double borderRadius;
  final EdgeInsets padding;
  final Color color;
  final Color textColor;
  final bool valid;
  final double width;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: CupertinoButton(
        onPressed: () => onPressed!(),
        color: valid ? color : CupertinoColors.systemGrey,
        borderRadius: BorderRadius.circular(borderRadius),
        pressedOpacity: 0.8,
        padding: padding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                color: textColor,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: TextStyle(
                fontSize: FontSizes.lg,
                // fontFamily: FontFamily.body,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    this.onPressed,
    required this.text,
    this.borderRadius = 10,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    this.color = AppColors.primaryGreen,
    this.borderColor = AppColors.primaryWhite,
    this.textColor = AppColors.primaryWhite,
    this.width = double.infinity,
    this.overlayColor,
  });

  final VoidCallback? onPressed;
  final String text;
  final double borderRadius;
  final EdgeInsets padding;
  final Color color;
  final Color textColor;
  final double width;
  final Color borderColor;
  final Color? overlayColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: () => onPressed!(),
        style: ButtonStyle(
          overlayColor: MaterialStateProperty.all(overlayColor),
          elevation: MaterialStateProperty.all(0),
          backgroundColor: MaterialStateProperty.all(color),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              side: BorderSide(
                color: borderColor,
                width: 1,
              ),
            ),
          ),
        ),
        child: Padding(
          padding: padding,
          child: Text(
            text,
            style: TextStyle(
              fontSize: FontSizes.lg,
              // fontFamily: FontFamily.body,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class OutlinedButtonUI extends StatelessWidget {
  const OutlinedButtonUI({
    super.key,
    this.onPressed,
    required this.text,
    this.borderRadius = 10,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    this.color = AppColors.primaryWhite,
    this.borderColor = AppColors.primaryBlack,
    this.textColor = AppColors.primaryBlack,
    this.width = double.infinity,
    this.overlayColor,
    this.fontSize = FontSizes.lg,
  });

  final VoidCallback? onPressed;
  final String text;
  final double borderRadius;
  final EdgeInsets padding;
  final Color color;
  final Color textColor;
  final double width;
  final Color borderColor;
  final Color? overlayColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: () => onPressed!(),
        style: ButtonStyle(
          overlayColor: overlayColor == null
              ? MaterialStateProperty.all(
                  AppColors.primaryBlack.withOpacity(0.1))
              : MaterialStateProperty.all(overlayColor),
          elevation: MaterialStateProperty.all(0),
          backgroundColor: MaterialStateProperty.all(color),
          shape: MaterialStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              side: BorderSide(
                color: borderColor,
                width: 1,
              ),
            ),
          ),
        ),
        child: Padding(
          padding: padding,
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              // fontFamily: FontFamily.body,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// ghost button
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    this.onPressed,
    required this.text,
    this.borderRadius = 10,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    this.textColor = AppColors.primaryBlack,
    this.width = double.infinity,
  });

  final VoidCallback? onPressed;
  final String text;
  final double borderRadius;
  final EdgeInsets padding;
  final Color textColor;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: CupertinoButton(
        onPressed: () => onPressed!(),
        color: AppColors.primaryLightGray,
        borderRadius: BorderRadius.circular(borderRadius),
        pressedOpacity: 0.8,
        padding: padding,
        child: Text(
          text,
          style: TextStyle(
            fontSize: FontSizes.lg,
            // fontFamily: FontFamily.body,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
