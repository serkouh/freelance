import 'dart:convert';

import 'package:chauffeur/screens/Trips.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/screens/trajets_screen.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/utils/constants/variables.dart';

import 'package:flutter/material.dart';
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/utils/constants/sizes.dart';
import 'package:chauffeur/widgets/driver_info_draggable_sheet.dart';
import 'package:chauffeur/widgets/drop_off_draggable_sheet.dart';
import 'package:chauffeur/widgets/select_car_draggable_sheet.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

enum BottomSheetType {
  //Timing,
  // takeOff,
  dropOff,
  selectCar,
  driverInfo,
  // passengerss
}

class BottomSelectSheet extends StatefulWidget {
  BottomSelectSheet({
    required this.onCarSelectSheet,
    required this.leftCarSelectSheet,
    required this.ondepart,
    required this.onarrive,
    required this.reservation,
    required this.updatestep,
    required this.comesfromjail,
    required this.showdialog,
    required this.stopandcontinue,
    this.step = 0,
    super.key,
  });
  bool comesfromjail;
  ReservationHandler reservation;
  final VoidCallback onCarSelectSheet;
  final Function(int step) updatestep;
  final Function(String address, double latitude, double longitude) ondepart;
  final Function(String address) onarrive;
  final VoidCallback leftCarSelectSheet;
  final Function(Trip client) showdialog;
  final Function(bool value) stopandcontinue;
  int step = 0;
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
  bool _isAtTop = false;
  double _percentage = 0.0;
  String auto = '0';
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
    if (sheet == widget.reservation.currentSheet) {
      return;
    }

    setState(() {
      widget.reservation.currentSheet = sheet;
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.step == 4) {
      widget.reservation.currentSheet = BottomSheetType.driverInfo;
    }
    initilizeRequest(widget.reservation);
  }

  Future<void> initilizeRequest(ReservationHandler reservation) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id2');

      final body = jsonEncode({
        'chauffeur_id': int.parse(userId ?? '0'),
      });

      final response = await http.post(
        Uri.parse("$apiurl/connectScanChauffeur"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        print(userId);
        ReservationHandler cars = ReservationHandler().fromJson(
            jsonDecode(response.body)['lastReservation'], reservation);
        cars.printData();

        reservation = cars;
        if (cars.distance != 0) {
          auto = '1';
          _toggleSheet(sheet: BottomSheetType.driverInfo);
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
    print(widget.reservation.currentSheet);
    return WillPopScope(
      onWillPop: () async {
        try {
          TimingController.animateTo(SHEET_HEIGHT,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut);
          dropOffSheetController.animateTo(0.3,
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
          print(e);
        }
        if (!_isAtTop) {
          if (widget.reservation.currentSheet == BottomSheetType.driverInfo) {
            showSnackbar(context, "Can't go back");
          } else if (widget.reservation.currentSheet ==
              BottomSheetType.selectCar) {
            "if double tap then close the app";
          } else if (widget.reservation.currentSheet ==
              BottomSheetType.dropOff) {
            widget.reservation.AllClient = [];
            _toggleSheet(sheet: BottomSheetType.selectCar);
            widget.reservation.changestep(0, "back button");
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
          child: /* widget.reservation.currentSheet == BottomSheetType.Timing
              ? DraggableScrollableSheet(
                  controller: TimingController,
                  key: const ValueKey<BottomSheetType>(BottomSheetType.Timing),
                  initialChildSize: SHEET_HEIGHT,
                  minChildSize: SHEET_HEIGHT,
                  snapSizes: const [SHEET_HEIGHT, 1],
                  snap: true,
                  snapAnimationDuration: const Duration(milliseconds: 200),
                  builder: (BuildContext context,
                      ScrollController scrollController) {
                    return SelectTime(
                      //  dropOffSheetController: passengersController,
                      onDropOffSelected: () async {
                        widget.updatestep(0);
                        // await widget.reservation.sendDataToBackend();
                        _toggleSheet(sheet: BottomSheetType.selectCar);
                      },
                      reservation: widget.reservation,
                    );
                  })
              : */
              widget.reservation.currentSheet == BottomSheetType.dropOff &&
                      auto == '0'
                  ? DropOffDraggableSheet(
                      key: const ValueKey<BottomSheetType>(
                          BottomSheetType.dropOff),
                      dropOffSheetController: dropOffSheetController,
                      isAtTop: _isAtTop,
                      onDropOffSelected: () {
                        if (widget.reservation.selected_car != null) {
                          widget.reservation.changestep(2, "car selected");
                          _toggleSheet(sheet: BottomSheetType.driverInfo);
                          widget.onCarSelectSheet();
                        } else {
                          showSnackbar(context, "error");
                        }
                      },
                      ondepart:
                          (String address, double latitude, double longitude) {
                        widget.ondepart(address, latitude, longitude);
                      },
                      reservation: widget.reservation,
                    )
                  : widget.reservation.currentSheet ==
                              BottomSheetType.selectCar &&
                          auto == '0'
                      ? SelectCarDraggableSheet(
                          comesfromjail: widget.comesfromjail,
                          stopandcontinue: (value) {
                            widget.stopandcontinue(value);
                          },
                          rebuild: () {
                            widget.onCarSelectSheet();
                          },
                          showdialog: widget.showdialog,
                          goinglive: (value) {
                            widget.onarrive(value);
                          },
                          reservation: widget.reservation,
                          key: const ValueKey<BottomSheetType>(
                              BottomSheetType.selectCar),
                          selectCarSheetController: selectCarSheetController,
                          percentage: _percentage,
                          onCarSelected: () async {
                            _toggleSheet(sheet: BottomSheetType.dropOff);
                            widget.onCarSelectSheet();
                            widget.reservation.step = (1);
                          },
                        )
                      : DriverInfoDraggableSheet(
                          reservation: widget.reservation,
                          key: const ValueKey<BottomSheetType>(
                              BottomSheetType.driverInfo),
                          driverInfoSheetController: driverInfoSheetController,
                        ),
        ),
      ),
    );
  }

  _showCongratulatoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: 0.0,
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 20,
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16.0),
                    topRight: Radius.circular(16.0),
                  ),
                  child: Image.asset(
                    'assets/images/icons/Screenshot 2024-04-03 183011.png', // Replace with your image asset path
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Congratulations!',
                    style: TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'You have arrived',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  onPressed: () async {
                    //   await widget.reservation.EndReservation();
                    Navigator.pop(context);

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HomeScreen(
                          comesfromjail: false,
                        ),
                      ),
                      (Route<dynamic> route) => false,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TrajetsScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreenDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        );
      },
    );
  }
}
