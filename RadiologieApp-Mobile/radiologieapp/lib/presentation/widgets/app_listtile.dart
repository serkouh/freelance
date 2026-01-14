import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class DefaultListTile extends StatelessWidget {
  const DefaultListTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.color,
    this.subtitle,
    this.removeDivider = false,
    this.removeTrailingIcon = false,
  });

  final String title;
  final IconData icon;
  final Function onTap;
  final Color? color;
  final String? subtitle;
  final bool removeDivider;
  final bool removeTrailingIcon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap();
      },
      child: Column(
        children: [
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: Paddings.base, vertical: 20),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: FontSizes.xl2,
                  color: color ?? Colors.black54,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: color ?? Colors.black,
                          fontSize: FontSizes.base,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            fontSize: FontSizes.sm,
                            color: Colors.black87,
                          ),
                        ),
                    ],
                  ),
                ),
                if (!removeTrailingIcon)
                  const Icon(
                    Remix.arrow_right_s_line,
                    size: FontSizes.xl2,
                    color: Colors.black54,
                  ),
              ],
            ),
          ),
          if (!removeDivider)
            const Padding(
              padding: EdgeInsets.only(left: 50),
              child: Divider(
                color: AppColors.primaryGray,
                thickness: 1,
                height: 0,
              ),
            ),
        ],
      ),
    );
  }
}
