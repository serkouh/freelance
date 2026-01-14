import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/utils/constants/sizes.dart';
import 'package:mojanah/widgets/confirm_location_box.dart';
import 'package:mojanah/widgets/drag_handle.dart';
import 'package:mojanah/widgets/search_location_box.dart';

class DropOffDraggableSheet extends StatelessWidget {
  DropOffDraggableSheet({
    super.key,
    required this.ondepart,
    required this.dropOffSheetController,
    required bool isAtTop,
    required this.onDropOffSelected,
    required this.reservation,
  }) : _isAtTop = isAtTop;

  ReservationHandler reservation;
  final DraggableScrollableController dropOffSheetController;
  final bool _isAtTop;
  final VoidCallback onDropOffSelected;
  final Function(String address, double latitude, double longitude) ondepart;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: dropOffSheetController,
      key: const ValueKey(1),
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
              const DragHandle(),
              const SizedBox(height: 10),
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
                              onclosed: () {
                                dropOffSheetController.animateTo(0,
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOut);
                              },
                              ondepart: (String address, double latitude,
                                  double longitude) {
                                ondepart(address, latitude, longitude);
                              },
                              reservation: reservation,
                            )
                          : ConfirmLocationBox(
                              reservation: reservation,
                              onDropOffSelected: onDropOffSelected,
                              openSearchBox: () {
                                dropOffSheetController.animateTo(1,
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
