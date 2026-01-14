import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/day_hours_selection_box.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class AnnonceDetailsScreen extends StatefulWidget {
  const AnnonceDetailsScreen({super.key});

  @override
  State<AnnonceDetailsScreen> createState() => _AnnonceDetailsScreenState();
}

class _AnnonceDetailsScreenState extends State<AnnonceDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryLightGray,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.symmetric(
                  vertical: Paddings.base,
                ),
                child: Column(
                  children: [
                    const DayHoursSelectionBox(),
                    SizedBox(height: Spacing.base),
                    const DayHoursSelectionBox(),
                    SizedBox(height: Spacing.base),
                    const DayHoursSelectionBox(),
                    SizedBox(height: Spacing.base),
                    const DayHoursSelectionBox(),
                    SizedBox(height: Spacing.base),
                    const DayHoursSelectionBox(),
                  ],
                ),
              ),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primaryWhite,
        border: Border(
          top: BorderSide(
            color: AppColors.primaryGray,
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Paddings.base,
        vertical: Paddings.base,
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlineButton(
              color: AppColors.primaryWhite,
              textColor: AppColors.primaryBlack,
              text: 'Supprimer',
              borderColor: AppColors.primaryBlack,
              overlayColor: AppColors.primaryBlack.withOpacity(0.1),
              padding:
                  EdgeInsets.symmetric(vertical: 13, horizontal: Paddings.base),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
          const SizedBox(width: 10),
          // btn
          Expanded(
            child: DefaultButton(
              color: AppColors.primaryBlue,
              text: 'Valider',
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(
          Remix.arrow_left_line,
          size: FontSizes.xl4,
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
