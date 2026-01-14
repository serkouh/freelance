import 'package:radiologieapp/backend/etablissement.dart';
import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/presentation/widgets/ui/check_box_ui.dart';
import 'package:flutter/material.dart';

class ListTileCheckbox extends StatelessWidget {
  final Etablissement title;
  final IconData? icon;
  final Function(Etablissement) onTap;

  const ListTileCheckbox({
    Key? key,
    required this.title,
    this.icon,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title.nom,
        style: const TextStyle(
          fontSize: FontSizes.base,
          color: AppColors.primaryBlack,
        ),
      ),
      leading: icon != null
          ? CircleAvatar(
              backgroundColor: AppColors.primaryGray,
              child: Icon(
                icon,
                color: AppColors.primaryBlack,
              ),
            )
          : null,
      trailing: CheckBoxUI(
          onChanged: (value) {
            onTap(title);
          },
          value: title.selected),
    );
  }
}

class ListTileCheckboxstring extends StatelessWidget {
  const ListTileCheckboxstring({
    super.key,
    required this.title,
    this.icon,
  });

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: FontSizes.base,
          color: AppColors.primaryBlack,
        ),
      ),
      leading: icon != null
          ? CircleAvatar(
              backgroundColor: AppColors.primaryGray,
              child: Icon(
                icon,
                color: AppColors.primaryBlack,
              ),
            )
          : null,
      trailing: const CheckBoxUI(),
    );
  }
}
