import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/buttons.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/input_styles.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/ui/check_box_ui.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/modal_sheet_wrapper.dart';
import 'package:radiologieapp/presentation/widgets/wrappers/rounded_container.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class DayHoursSelectionBox extends StatelessWidget {
  const DayHoursSelectionBox({
    super.key,
    this.allowEdit = true,
  });

  final bool allowEdit;

  @override
  Widget build(BuildContext context) {
    return RoundedContainer(
      child: Column(
        children: [
          _cardHeader(context),
          SizedBox(height: Spacing.base),
          const Divider(
            color: AppColors.primaryGray,
            height: 1,
          ),
          SizedBox(height: Spacing.xsmall),
          _morningHoursTile(),
          _afternoonHoursTile(),
          _nightHoursTile(),
        ],
      ),
    );
  }

  Widget _morningHoursTile() {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Spacing.xsmall,
      ),
      child: Row(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primaryGray,
                backgroundImage: AssetImage('assets/images/icons/morning.png'),
              ),
              SizedBox(width: Spacing.xsmall),
              const Text(
                'de 08:00 à 12:00 ~ 40 cs a 77%',
                style: TextStyle(
                  fontSize: FontSizes.sm,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (allowEdit) const CheckBoxUI()
        ],
      ),
    );
  }

  Widget _afternoonHoursTile() {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Spacing.xsmall,
      ),
      child: Row(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primaryGray,
                backgroundImage:
                    AssetImage('assets/images/icons/afternoon.png'),
              ),
              SizedBox(width: Spacing.xsmall),
              const Text(
                'de 13:00 à 18:00 ~ 40 cs a 77%',
                style: TextStyle(
                  fontSize: FontSizes.sm,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (allowEdit) const CheckBoxUI()
        ],
      ),
    );
  }

  Widget _nightHoursTile() {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Spacing.xsmall,
      ),
      child: Row(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.primaryGray,
                backgroundImage: AssetImage('assets/images/icons/night.png'),
              ),
              SizedBox(width: Spacing.xsmall),
              const Text(
                'de 21:00 à 08:00 ~ 80 cs a 77%',
                style: TextStyle(
                  fontSize: FontSizes.sm,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (allowEdit) const CheckBoxUI()
        ],
      ),
    );
  }

  Widget _cardHeader(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '1 janv',
              style: TextStyle(
                fontSize: FontSizes.sm,
                color: Colors.black87,
              ),
            ),

            /// TODO: well, this feature had to be canceled you can remove it :)
            if (false)
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  showModalBottomSheet(
                    isScrollControlled: true,
                    context: context,
                    builder: (context) {
                      return StatefulBuilder(builder: (context, setState) {
                        return _buildBottomSheet(
                            state: setState, context: context);
                      });
                    },
                  );
                },
                child: Row(
                  children: [
                    const Text(
                      'CA estimé : 100€',
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontSize: FontSizes.base,
                        color: AppColors.primaryBlack,
                      ),
                    ),
                    SizedBox(width: Spacing.xxsmall),
                    const Icon(
                      Remix.edit_2_line,
                      size: FontSizes.xl,
                      color: AppColors.primaryBlack,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomSheet({
    required Function(VoidCallback) state,
    required BuildContext context,
  }) {
    return ModalSheetWrapper(
      title: 'Modifier les estimations de lun',
      height: MediaQuery.sizeOf(context).height * 0.5,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Paddings.base,
          vertical: Paddings.base,
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Text(
                  'CA estimé : ',
                  style: TextStyle(
                    fontSize: FontSizes.base,
                    color: AppColors.primaryBlack,
                  ),
                ),
                SizedBox(width: Spacing.xsmall),
                SizedBox(
                  width: 100,
                  child: TextField(
                    decoration:
                        InputStyles.primaryInputDecoration(hintText: '100 €'),
                  ),
                ),
              ],
            ),
            const Spacer(),
            DefaultButton(
              text: 'Valider',
              color: AppColors.primaryBlue,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
