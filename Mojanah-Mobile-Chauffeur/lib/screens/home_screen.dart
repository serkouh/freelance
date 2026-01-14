import 'dart:async';
import 'dart:collection';

import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/Trips.dart';

import 'package:chauffeur/widgets/notif.dart';
import 'package:flutter/material.dart';

import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/widgets/app_drawer.dart';
import 'package:chauffeur/widgets/bottom_select_sheet.dart';
import 'package:chauffeur/widgets/drawer_toggle.dart';
import 'package:chauffeur/widgets/map_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:just_audio/just_audio.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key, required this.comesfromjail});
  bool comesfromjail;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Queue<DialogItem> _dialogQueue = Queue<DialogItem>();
  bool _isDialogShowing = false;
  bool userIsOnSelectCarSheet = false;
  late ReservationHandler reservation;
  String golive2 = '0';
  List<Trip> ListTrip = [];
  init() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      golive2 = prefs.getString('golive2') ?? '2';
    });
  }

  String selectedLanguage = 'french';
  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    init();
    _loadLanguage();
    reservation = ReservationHandler();
    reservation.GetAllCars();
    ListTrip = reservation.AllClient;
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
                    reservation: reservation,
                    screenHeight: constraints.maxHeight,
                    userIsOnSelectCarSheet: userIsOnSelectCarSheet,
                  ),
                );
              },
            ),
            DrawerToggle(
              title: golive2,
              reservation: reservation,
            ),
            BottomSelectSheet(
              comesfromjail: widget.comesfromjail,
              stopandcontinue: (value) {
                pauseResumeDialogQueue(value);
              },
              showdialog: (Trip client) {
                _addDialogToQueue(context, client);
              },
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
              reservation: reservation,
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

  bool _pauseDialogQueue = false;

  void _addDialogToQueue(BuildContext context, Trip client) {
    setState(() {
      // Check if the trip with the same ID already exists in the queue
      bool tripAlreadyExists =
          _dialogQueue.any((item) => item.client.id == client.id);

      if (!tripAlreadyExists) {
        _dialogQueue.add(DialogItem(context, client));
        _showNextDialog();
      } else {
        // Handle the case where the trip is already in the queue (optional)
        showSnackbar(
            context, "Trip with ID ${client.id} is already in the queue.");
      }
    });
  }

  Future<void> _showNextDialog() async {
    if (!_isDialogShowing && _dialogQueue.isNotEmpty && !_pauseDialogQueue) {
      DialogItem dialogIte = _dialogQueue.removeFirst();
      _isDialogShowing = true;

      AudioPlayer player = AudioPlayer();
      await player.setAsset("assets/images/icons/dogru-128492 (1).mp3");
      player.play();
      showModalBottomSheet(
        context: dialogIte.context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) {
          return Wrap(
            children: [
              CustomDialog(
                context: dialogIte.context,
                stopandcontinue: (value) {
                  pauseResumeDialogQueue(value);
                },
                onDropOffSelected: () {
                  if (reservation.selected_car != null) {
                    reservation.changestep(2, "car selected");
                    reservation.currentSheet = BottomSheetType.driverInfo;
                    setState(() {});
                  } else {
                    showSnackbar(context, "error");
                  }
                },
                dialogItem: dialogIte,
                reservation: reservation,
              ),
            ],
          );
        },
      ).then((_) {
        _isDialogShowing = false;
        player.pause();
        if (reservation.currentSheet != BottomSheetType.driverInfo) {
          _showNextDialog();
        }
      });

      Future.delayed(const Duration(seconds: 15), () {
        if (Navigator.of(dialogIte.context).canPop()) {
          player.pause();
          Navigator.of(dialogIte.context).pop();
        }
      });
    }
  }

// Method to pause or resume the dialog queue
  void pauseResumeDialogQueue(bool pause) {
    setState(() {
      _pauseDialogQueue = pause;
    });
  }

  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}

class DialogItem {
  final BuildContext context;
  final Trip client;

  DialogItem(this.context, this.client);
}
