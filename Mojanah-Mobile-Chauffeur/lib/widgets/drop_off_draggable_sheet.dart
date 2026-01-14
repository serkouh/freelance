import 'dart:async';

import 'package:flutter/material.dart';
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/widgets/confirm_location_box.dart';
import 'package:chauffeur/widgets/drag_handle.dart';
import 'package:chauffeur/widgets/search_location_box.dart';

class DropOffDraggableSheet extends StatefulWidget {
  const DropOffDraggableSheet({
    Key? key,
    required this.ondepart,
    required this.dropOffSheetController,
    required bool isAtTop,
    required this.onDropOffSelected,
    required this.reservation,
  })  : _isAtTop = isAtTop,
        super(key: key);

  final ReservationHandler reservation;
  final DraggableScrollableController dropOffSheetController;
  final bool _isAtTop;
  final VoidCallback onDropOffSelected;
  final Function(String address, double latitude, double longitude) ondepart;

  @override
  _DropOffDraggableSheetState createState() => _DropOffDraggableSheetState();
}

class _DropOffDraggableSheetState extends State<DropOffDraggableSheet> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    if (widget.reservation.step > 0) {
      start();
    }
  }

  Future start() async {
    await widget.reservation.connectAndDisconnectChauffeur();
    setState(() {});
  }

  @override
  void dispose() {
    // Cancel the timer when the widget is disposed
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: widget.dropOffSheetController,
      key: const ValueKey(1),
      initialChildSize: 0.3,
      minChildSize: 0.3,
      snapSizes: const [0.3, 1],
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
                      child: widget._isAtTop
                          ? SearchLocationBox(
                              reservation: widget.reservation,
                              onclosed: () {
                                widget.dropOffSheetController.animateTo(0,
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOut);
                              },
                              ondepart: (String address, double latitude,
                                  double longitude) {
                                widget.ondepart(address, latitude, longitude);
                              },
                            )
                          : ConfirmLocationBox(
                              reservation: widget.reservation,
                              onDropOffSelected: widget.onDropOffSelected,
                              openSearchBox: () {
                                widget.dropOffSheetController.animateTo(1,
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
