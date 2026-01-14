import 'dart:collection';

import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/widgets/app_drawer.dart';
import 'package:chauffeur/widgets/bottom_select_sheet.dart';
import 'package:chauffeur/widgets/drawer_toggle.dart';
import 'package:chauffeur/widgets/map_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ContinueTrajectScreen extends StatefulWidget {
  ReservationHandler reservation;

  ContinueTrajectScreen({
    super.key,
    required this.reservation,
  });

  @override
  State<ContinueTrajectScreen> createState() => _ContinueTrajectScreenState();
}

class _ContinueTrajectScreenState extends State<ContinueTrajectScreen> {
  final Queue<DialogItem> _dialogQueue = Queue<DialogItem>();
  bool _isDialogShowing = false;
  bool userIsOnSelectCarSheet = true;
  String golive2 = '0';

  init() async {
    const storage = FlutterSecureStorage();
    String? value = await storage.read(key: 'golive2') ?? '2';
    setState(() {
      golive2 = value;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SizedBox(
                  height: constraints.maxHeight,
                  child: MapWidget(
                    onchaged: (latitude, longitude) async {
                      //   await reservation.setPickUpLocation(latitude, longitude);
                      setState(() {});
                    },
                    reservation: widget.reservation,
                    screenHeight: constraints.maxHeight,
                    userIsOnSelectCarSheet: userIsOnSelectCarSheet,
                  ),
                );
              },
            ),
            DrawerToggle(
              title: golive2,
              reservation: widget.reservation,
            ),
            BottomSelectSheet(
              comesfromjail: false,
              stopandcontinue: (value) {},
              showdialog: (Trip client) {
                _addDialogToQueue(context, client);
              },
              step: 4,
              updatestep: (value) {
                // reservation.changestep(value);
                if (value == 2) {
                  setState(() {
                    userIsOnSelectCarSheet = true;
                  });
                } else {
                  setState(() {});
                }
              },
              reservation: widget.reservation,
              onarrive: (value) {
                setState(() {
                  golive2 = value;
                });
              },
              ondepart: (address, latitude, longitude) {
                //  reservation.storeAddressdepart(address, latitude, longitude);
              },
              onCarSelectSheet: () {
                setState(
                  () {
                    //   userIsOnSelectCarSheet = true;
                  },
                );
              },
              leftCarSelectSheet: () {
                setState(
                  () {
                    userIsOnSelectCarSheet = false;
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _addDialogToQueue(BuildContext context, Trip client) {
    _dialogQueue.add(DialogItem(context, client));
    _showNextDialog();
  }

  void _showNextDialog() {
    if (!_isDialogShowing && _dialogQueue.isNotEmpty) {
      final DialogItem dialogItem = _dialogQueue.removeFirst();
      _isDialogShowing = true;

      showDialog(
        context: dialogItem.context,
        builder: (BuildContext context) {
          return Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 50.0),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.8,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 50),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  Text(
                                    dialogItem.client.departPlace,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Telephone: ${dialogItem.client.phone}',
                                    style: const TextStyle(
                                        fontSize: 18, color: Colors.black54),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Price: ${dialogItem.client.price}',
                                    style: const TextStyle(
                                        fontSize: 20, color: Colors.green),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: const Text('Accept'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: const CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.grey,
                            child: Icon(Icons.close,
                                color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        barrierDismissible: true,
        barrierColor: Colors.black54,
      ).then((_) {
        _isDialogShowing = false;
        _showNextDialog();
      });

      Future.delayed(const Duration(seconds: 3), () {
        if (Navigator.of(dialogItem.context).canPop()) {
          Navigator.of(dialogItem.context).pop();
        }
      });
    }
  }
}
