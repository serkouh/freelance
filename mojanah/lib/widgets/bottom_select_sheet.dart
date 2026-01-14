import 'dart:convert';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/utils/constants/sizes.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:mojanah/widgets/SelectTime.dart';
import 'package:mojanah/widgets/driver_info_draggable_sheet.dart';
import 'package:mojanah/widgets/drop_off_draggable_sheet.dart';
import 'package:mojanah/widgets/passengerswidget.dart';
import 'package:mojanah/widgets/select_car_draggable_sheet.dart';
import 'package:mojanah/widgets/take_off_draggable_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

enum BottomSheetType {
  Timing,
  takeOff,
  dropOff,
  selectCar,
  driverInfo,
  passengerss
}

class BottomSelectSheet extends StatefulWidget {
  BottomSelectSheet({
    required this.Continue,
    required this.onCarSelectSheet,
    required this.leftCarSelectSheet,
    required this.ondepart,
    required this.onarrive,
    required this.reservation,
    required this.updatestep,
    required this.userIsOnSelectCarSheet,
    this.step = 0,
    super.key,
  });
  bool userIsOnSelectCarSheet;
  int step = 0;
  ReservationHandler reservation;
  final VoidCallback onCarSelectSheet;
  final Function(int step) updatestep;
  final Function(String address, double latitude, double longitude) ondepart;
  final Function(String address, double latitude, double longitude) onarrive;
  final VoidCallback leftCarSelectSheet;
  String Continue;

  @override
  State<BottomSelectSheet> createState() => _BottomSelectSheetState();
}

class _BottomSelectSheetState extends State<BottomSelectSheet> {
  DraggableScrollableController dropOffSheetController =
      DraggableScrollableController();
  DraggableScrollableController TimingController =
      DraggableScrollableController();
  DraggableScrollableController passengersController =
      DraggableScrollableController();
  DraggableScrollableController takeOffSheetController =
      DraggableScrollableController();
  DraggableScrollableController selectCarSheetController =
      DraggableScrollableController();
  DraggableScrollableController driverInfoSheetController =
      DraggableScrollableController();
  BottomSheetType _currentSheet = BottomSheetType.Timing;
  bool _isAtTop = false;
  double _percentage = 0.0;

  @override
  void dispose() {
    dropOffSheetController.dispose();
    takeOffSheetController.dispose();
    selectCarSheetController.dispose();
    driverInfoSheetController.dispose();
    passengersController.dispose();
    TimingController.dispose();
    super.dispose();
  }

  _toggleSheet({required BottomSheetType sheet}) async {
    if (sheet == _currentSheet) {
      return;
    }

    setState(() {
      _currentSheet = sheet;
    });

    if (sheet == BottomSheetType.selectCar) {
      widget.onCarSelectSheet();
    }
  }

  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  double? latitude;
  double? longitude;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.step == 4) {
      _currentSheet = BottomSheetType.driverInfo;
    }
    if (widget.Continue == 'yes') {
      initilizeRequest(widget.reservation);
    }
  }

  void showLocationErrorSnackbar(String errorMessage) {
    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: 'Erreur de localisation',
        message: errorMessage,
        contentType: ContentType.warning,
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  Future<void> initilizeRequest(ReservationHandler reservation) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id');

      final body = jsonEncode({
        'client_id': userId,
      });

      final response = await http.post(
        Uri.parse("$apiurl/connectClinetScan"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        ReservationHandler cars = ReservationHandler().fromJson(
            jsonDecode(response.body)['lastReservation'], reservation);
        cars.printData();

        reservation = cars;
        if (cars.distance != 0) {
          _toggleSheet(sheet: BottomSheetType.driverInfo);
          widget.userIsOnSelectCarSheet = true;
        }
        setState(() {});
        print('got the reservation sucessfully');
      } else {
        throw Exception('Failed to get reservation');
      }
    } catch (e) {
      print('Error: $e');
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    print(_currentSheet);
    return WillPopScope(
      onWillPop: () async {
        try {
          TimingController.animateTo(SHEET_HEIGHT,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut);
          dropOffSheetController.animateTo(SHEET_HEIGHT,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut);
          passengersController.animateTo(SHEET_HEIGHT,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut);
          takeOffSheetController.animateTo(SHEET_HEIGHT,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut);
          selectCarSheetController.animateTo(
              SHEET_HEIGHT + SHEET_CAR_DIFFERENCE,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut);
          driverInfoSheetController.animateTo(
              SHEET_HEIGHT + SHEET_CAR_DIFFERENCE,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut);
        } catch (e) {
          print("+++++++++++++++++++++++++++++++++++++");
          print(e);
        }
        if (!_isAtTop) {
          if (_currentSheet == BottomSheetType.driverInfo) {
            /*  _toggleSheet(sheet: BottomSheetType.selectCar);
            widget.updatestep(3);*/
            showSnackbar(context, "Can't go back");
          } else if (_currentSheet == BottomSheetType.selectCar) {
            widget.leftCarSelectSheet();
            _toggleSheet(sheet: BottomSheetType.takeOff);
            widget.updatestep(1);
          } else if (_currentSheet == BottomSheetType.takeOff) {
            _toggleSheet(sheet: BottomSheetType.dropOff);
            widget.updatestep(0);
          } else if (_currentSheet == BottomSheetType.passengerss) {
            _toggleSheet(sheet: BottomSheetType.takeOff);
            widget.updatestep(1);
          } else if (_currentSheet == BottomSheetType.dropOff) {
            _toggleSheet(sheet: BottomSheetType.Timing);
            widget.updatestep(-1);
          }
        }

        return false;
      },
      child: NotificationListener<DraggableScrollableNotification>(
        onNotification: (DraggableScrollableNotification notification) {
          setState(() {
            _percentage =
                (notification.extent - SHEET_HEIGHT - SHEET_CAR_DIFFERENCE) /
                    (1.0 - SHEET_HEIGHT - SHEET_CAR_DIFFERENCE);
          });

          // 0.7 is the threshold to determine if the sheet is at the top "70% of the screen"
          if (notification.extent >= (0.7) && !_isAtTop) {
            setState(() {
              _isAtTop = true;
            });
          } else if (notification.extent < (0.7) && _isAtTop) {
            setState(() {
              _isAtTop = false;
            });
          }
          return true;
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            var begin = const Offset(0.0, 1.0);
            var end = Offset.zero;
            var tween = Tween(begin: begin, end: end)
                .chain(CurveTween(curve: Curves.ease));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          child: _currentSheet == BottomSheetType.Timing
              ? DraggableScrollableSheet(
                  controller: TimingController,
                  key: const ValueKey<BottomSheetType>(BottomSheetType.Timing),
                  initialChildSize: 0.4,
                  minChildSize: 0.4,
                  snapSizes: const [0.4, 1],
                  snap: true,
                  snapAnimationDuration: const Duration(milliseconds: 200),
                  builder: (BuildContext context,
                      ScrollController scrollController) {
                    return SelectTime(
                      //  dropOffSheetController: passengersController,
                      onDropOffSelected: () async {
                        widget.updatestep(0);
                        // await widget.reservation.sendDataToBackend();
                        _toggleSheet(sheet: BottomSheetType.dropOff);
                      },
                      reservation: widget.reservation,
                    );
                  })
              : _currentSheet == BottomSheetType.dropOff
                  ? DropOffDraggableSheet(
                      key: const ValueKey<BottomSheetType>(
                          BottomSheetType.dropOff),
                      dropOffSheetController: dropOffSheetController,
                      isAtTop: _isAtTop,
                      onDropOffSelected: () {
                        if (widget.reservation.address_depart != null) {
                          widget.updatestep(1);
                          _toggleSheet(sheet: BottomSheetType.takeOff);
                        } else {
                          showSnackbar(context, "Choisir une adresse");
                        }
                      },
                      ondepart:
                          (String address, double latitude, double longitude) {
                        widget.ondepart(address, latitude, longitude);
                      },
                      reservation: widget.reservation,
                    )
                  : _currentSheet == BottomSheetType.takeOff
                      ? TakeOffDraggableSheet(
                          reservation: widget.reservation,
                          onarrive: (String address, double latitude,
                              double longitude) {
                            widget.onarrive(address, latitude, longitude);
                          },
                          key: const ValueKey<BottomSheetType>(
                              BottomSheetType.takeOff),
                          takeOffSheetController: takeOffSheetController,
                          isAtTop: _isAtTop,
                          onTakeOffSelected: () async {
                            if (widget.reservation.address_arrive != null) {
                              widget.updatestep(3);
                              await widget.reservation.sendDataToBackend();
                              _toggleSheet(sheet: BottomSheetType.selectCar);
                              setState(() {});
                            } else {
                              showSnackbar(context, "Choisir une adresse");
                            }
                          },
                        )
                      : _currentSheet == BottomSheetType.selectCar
                          ? SelectCarDraggableSheet(
                              reservation: widget.reservation,
                              key: const ValueKey<BottomSheetType>(
                                  BottomSheetType.selectCar),
                              selectCarSheetController:
                                  selectCarSheetController,
                              percentage: _percentage,
                              onCarSelected: () {
                                if (widget.reservation.selected_car != null) {
                                  widget.updatestep(4);
                                  _toggleSheet(
                                      sheet: BottomSheetType.driverInfo);
                                } else {
                                  showSnackbar(context, "Choisir une adresse");
                                }
                              },
                            )
                          : _currentSheet == BottomSheetType.passengerss
                              ? DraggableScrollableSheet(
                                  controller: passengersController,
                                  key: const ValueKey<BottomSheetType>(
                                      BottomSheetType.passengerss),
                                  initialChildSize: SHEET_HEIGHT,
                                  minChildSize: SHEET_HEIGHT,
                                  snapSizes: const [SHEET_HEIGHT, 1],
                                  snap: true,
                                  snapAnimationDuration:
                                      const Duration(milliseconds: 200),
                                  builder: (BuildContext context,
                                      ScrollController scrollController) {
                                    return PassengersWidget(
                                      //  dropOffSheetController: passengersController,
                                      onDropOffSelected: () async {
                                        widget.updatestep(3);
                                        await widget.reservation
                                            .sendDataToBackend();
                                        _toggleSheet(
                                            sheet: BottomSheetType.selectCar);

                                        setState(() {});
                                      },
                                      reservation: widget.reservation,
                                    );
                                  })
                              : DriverInfoDraggableSheet(
                                  reservation: widget.reservation,
                                  key: const ValueKey<BottomSheetType>(
                                      BottomSheetType.driverInfo),
                                  driverInfoSheetController:
                                      driverInfoSheetController,
                                ),
        ),
      ),
    );
  }
}
