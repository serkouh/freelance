import 'package:flutter/material.dart';
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';

class SelectPickupBox extends StatelessWidget {
  SelectPickupBox({
    super.key,
    required this.onTakeOffSelected,
    required this.openSearchBox,
    required this.reservation,
  });

  final VoidCallback onTakeOffSelected;
  final VoidCallback openSearchBox;
  ReservationHandler reservation;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Container(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pick-up Location',
              style: TextStyle(
                fontSize: FontSizes.x3Large,
                fontWeight: FontWeight.w900,
                color: Colors.grey.shade900,
              ),
            ),
            const SizedBox(height: 10),
            // this is the search bar
            GestureDetector(
              onTap: () {
                openSearchBox();
              },
              child: Row(
                children: [
                  // this is the search icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on_outlined,
                      size: 28,
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // this is the selected location text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selected Location',
                          style: TextStyle(
                            fontSize: FontSizes.large,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "",
                          style: TextStyle(
                            fontSize: FontSizes.medium,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // this is the button of confirm location
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  print('Confirm pickup Location');
                  onTakeOffSelected();
                },
                style: BtnStyles.primaryBtn(),
                child: const Text('Confirm Pick-up'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
