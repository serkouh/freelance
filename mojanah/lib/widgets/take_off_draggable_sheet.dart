import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/utils/constants/sizes.dart';
import 'package:mojanah/widgets/drag_handle.dart';
import 'package:mojanah/widgets/search_location_box.dart';
import 'package:mojanah/widgets/select_pickup_box.dart';

class TakeOffDraggableSheet extends StatelessWidget {
  TakeOffDraggableSheet({
    super.key,
    required this.reservation,
    required this.takeOffSheetController,
    required bool isAtTop,
    required this.onTakeOffSelected,
    required this.onarrive,
  }) : _isAtTop = isAtTop;

  ReservationHandler reservation;
  final DraggableScrollableController takeOffSheetController;
  final bool _isAtTop;
  final Function(String address, double latitude, double longitude) onarrive;

  final VoidCallback onTakeOffSelected;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: takeOffSheetController,
      key: const ValueKey(2),
      initialChildSize: SHEET_HEIGHT,
      minChildSize: SHEET_HEIGHT,
      snapSizes: const [SHEET_HEIGHT, 1],
      snap: true,
      snapAnimationDuration: const Duration(milliseconds: 200),
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Column(
            children: [
              // this is the drag handle
              const DragHandle(),
              const SizedBox(height: 10),
              // this is the search bar
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isAtTop
                          ? SearchLocationBox(
                              reservation: reservation,
                              onclosed: () {
                                takeOffSheetController.animateTo(0,
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOut);
                              },
                              ondepart: (String address, double latitude,
                                  double longitude) {
                                print("taking off");
                                onarrive(address, latitude, longitude);
                              },
                            )
                          : SelectPickupBox(
                              reservation: reservation,
                              onTakeOffSelected: onTakeOffSelected,
                              openSearchBox: () {
                                takeOffSheetController.animateTo(1,
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOut);
                              },
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
