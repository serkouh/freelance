import 'dart:async';
import 'dart:convert';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/backend/handlers/googleAuth.dart';
import 'package:chauffeur/screens/add_card_screen.dart';
import 'package:chauffeur/screens/cars/AllVoiture.dart';
import 'package:chauffeur/screens/cars/createCar.dart';
import 'package:chauffeur/screens/profile_screen.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:chauffeur/widgets/zoneDialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/backend/handlers/carModel.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/utils/constants/sizes.dart';
import 'package:chauffeur/widgets/drag_handle.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const BOTTOM_SHEET_HEIGHT = 134.0;

class SelectCarDraggableSheet extends StatefulWidget {
  SelectCarDraggableSheet(
      {super.key,
      required this.reservation,
      required this.rebuild,
      required DraggableScrollableController selectCarSheetController,
      required double percentage,
      required Function(String value) goinglive,
      required this.showdialog,
      required this.stopandcontinue,
      required this.comesfromjail,
      required VoidCallback onCarSelected})
      : _percentage = percentage,
        _selectCarSheetController = selectCarSheetController,
        onCarSelected = onCarSelected,
        goinglive = goinglive;

  final DraggableScrollableController _selectCarSheetController;
  final double _percentage;
  ReservationHandler reservation;
  final Function(bool value) stopandcontinue;

  final Function(Trip client) showdialog;
  final Function() rebuild;
  bool comesfromjail;
  final VoidCallback onCarSelected;
  Function(String value) goinglive;

  @override
  State<SelectCarDraggableSheet> createState() =>
      _SelectCarDraggableSheetState();
}

class _SelectCarDraggableSheetState extends State<SelectCarDraggableSheet> {
  late PusherChannelsFlutter pusherAnnuler;
  late PusherChannelsFlutter Pusher_accepted;
  bool _walletIsSelected = false;
  bool espece = false;
  bool card = false;
  String? valdie;
  double? latitude;
  double? longitude;
  String selectedLanguage = 'french';
  String golive2 = '0';
  String building = '0';
  bool probleme = true;

  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
    Future.delayed(const Duration(seconds: 5), () {
      setState(() {
        building = '1';
      });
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
    super.initState();
    fetchSavedUserData();
    _loadLanguage();

    baaa3();
  }

//69836685557
  @override
  void dispose() {
    pusherAnnuler.unsubscribe(channelName: 'reservation-annuler');
    pusherAnnuler.disconnect();
    Pusher_accepted.unsubscribe(channelName: 'reservation-store');
    Pusher_accepted.disconnect();
    super.dispose();
  }

  baaa3() async {
    SharedPreferences prefs0 = await SharedPreferences.getInstance();
    int radiat = int.parse(prefs0.getString('radiat') ?? '5');
    print("111111111111111111111 1");
    if (await canAccessLocation()) {
      print("111111111111111111111 2");

      await GoogleSignInHandler().updateradiation(radiat);
      String? defaultCar;
      final prefs = await SharedPreferences.getInstance();
      const storage = FlutterSecureStorage();
      String? value = await storage.read(key: 'golive2') ?? '2';

      golive2 = value;

      defaultCar = prefs.getString('default_car');
      print("111111111111111111111 3 $golive2 $defaultCar");

      if (defaultCar != 'null' &&
          defaultCar != '0' &&
          golive2 == '1' &&
          defaultCar != '') {
        print("111111111111111111111 4");

        setState(() {
          building = '1';
        });
        await widget.reservation.GetAllCars();
        widget.reservation.selected_car = widget.reservation.allcards
            .firstWhere((element) => element.id.toString() == defaultCar);

        await widget.reservation.connectAndDisconnectChauffeur();
        widget.reservation.islive = true;
        print("111111111111111111111 5");
        setState(() {});
        reservation_accepted();
        reservation_annuler();
        connectAndDisconnectChauffeur();
      } else {
        print("111111111111111111111 6");
        setState(() {
          building = '1';
          golive2 = '0';
        });
        if (defaultCar == 'null' || defaultCar == '0' || defaultCar == '') {
          /*  if (widget.comesfromjail == true) {
            _showCongratulatoryDialog(context);
          }*/
        }
      }
    } else {
      print("111111111111111111111 8");
      // showAllTimePermissionDialog(context);
    }
  }

  Future connectAndDisconnectChauffeur() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    String? defaultCarCat = prefs.getString('default_car_cat');
    print("pppppppppppppppppppppppppppppp$defaultCarCat");
    void onConnectionStateChange(dynamic currentState, dynamic previousState) {
      print("Connection: $currentState");
    }

    void onError(String message, int? code, dynamic e) {
      print("onError: $message code: $code exception: $e");
    }

    Future<void> onEvent(PusherEvent event) async {
      print("onEvent chauffeur 1: ${jsonDecode(event.data).toString()}");
      print(
          "sssssssssssssssssss${jsonDecode(event.data.toString())['data']['event']}");
      if (jsonDecode(event.data.toString())['data']['event'].toString() ==
              'reservation-annuler' ||
          jsonDecode(event.data.toString())['data']['event'].toString() ==
              'reservation-accepted') {
        print(
            ' ..................................................${jsonDecode(event.data.toString())['data']['data']}');
        try {
          widget.reservation.AllClient.removeWhere((trip) =>
              trip.id ==
              jsonDecode(event.data.toString())['data']['data']['id']
                  .toString());
          print("deleted ...................................................");
        } catch (e) {
          print(
              ' .................................................. Error: $e');
        }
        widget.rebuild();
        Future.delayed(const Duration(seconds: 2), () {
          widget.rebuild();
        });
      } else {
        print(defaultCarCat);
        print(jsonDecode(event.data)?['data']?['data']);
        print(((jsonDecode(event.data)?['data']?['data']
                ['category_vehicule_id'])
            .toString()));
        print(defaultCarCat);
        try {
          if (jsonDecode(event.data)?['data']?['data'] != null &&
              ((jsonDecode(event.data)?['data']?['data']
                          ['category_vehicule_id'])
                      .toString()) ==
                  defaultCarCat) {
            print("zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz 1");
            String idToRemove = jsonDecode(event.data.toString())['data']
                    ['data']['id']
                .toString();

// Check if there is a reservation with the same ID
            bool reservationExists = widget.reservation.AllClient
                .any((trip) => trip.id == idToRemove);
            if (!reservationExists && widget.reservation.inside == 0) {
              widget.reservation.AllClient.add(Trip.fromJson(
                  jsonDecode(event.data)?['data']?['data'], "pusher nadi"));
              print("zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz 2");
              final prefs = await SharedPreferences.getInstance();

              String? token = prefs.getString('token2');
              if (token.toString().length > 10) {
                widget.showdialog(Trip.fromJson(
                    jsonDecode(event.data)?['data']?['data'], "pusher nadi"));
              }
            }
          } else if (jsonDecode(event.data['id']) != null) {
            widget.reservation.AllClient.removeWhere(
                (trip) => trip.id == jsonDecode(event.data)['id'].toString());
          }
        } catch (e) {
          print('Error rr: $e');
        }
      }
    }

    void onSubscriptionError(String message, dynamic e) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onSubscriptionError: $message Exception: $e");
    }

    void onDecryptionFailure(String event, String reason) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onDecryptionFailure: $event reason: $reason");
    }

    void onMemberAdded(String channelName, PusherMember member) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onMemberAdded: $channelName user: $member");
    }

    void onMemberRemoved(String channelName, PusherMember member) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onMemberRemoved: $channelName user: $member");
    }

    void onSubscriptionCount(String channelName, int subscriptionCount) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print(
          "onSubscriptionCount: $channelName subscriptionCount: $subscriptionCount");
    }

    dynamic onAuthorizer(
        String channelName, String socketId, dynamic options) async {
      var authUrl = "$apiurl/connectAndDisconnectChauffeur";
      final Map<String, dynamic> body = {
        "vehicule_id": widget.reservation.selected_car!.id,
        "connect": 1,
        "chauffeur_id": int.parse(userId ?? '0'),
      };
      var result = await http.post(
        Uri.parse(authUrl),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );
      var json = jsonDecode(result.body);
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print(json);
      return json;
    }

    void onSubscriptionSucceeded(String channelName, dynamic data) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onSubscriptionSucceeded: $channelName data: $data");
      final me = Pusher_accepted.getChannel(channelName)?.me;
      print("Me: $me");
    }

    try {
      await Pusher_accepted.init(
        apiKey: "3ca89d3509f73d9722da",
        cluster: "mt1",
        onConnectionStateChange: onConnectionStateChange,
        onError: onError,
        onSubscriptionSucceeded: onSubscriptionSucceeded,
        onEvent: onEvent,
        onSubscriptionError: onSubscriptionError,
        onDecryptionFailure: onDecryptionFailure,
        onMemberAdded: onMemberAdded,
        onMemberRemoved: onMemberRemoved,
        onSubscriptionCount: onSubscriptionCount,
        onAuthorizer: onAuthorizer,
      );
      await Pusher_accepted.subscribe(channelName: 'reservation-store');
      await Pusher_accepted.connect();
    } catch (e) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("error in initialization: $e");
    }
    widget.onCarSelected();
  }

  Future reservation_annuler() async {
    final prefs = await SharedPreferences.getInstance();
    String? defaultCarCat = prefs.getString('default_car_cat');
    print("$defaultCarCat");
    final pusherAnnuler = PusherChannelsFlutter.getInstance();

    void onConnectionStateChange(dynamic currentState, dynamic previousState) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("Connection: $currentState");
    }

    void onError(String message, int? code, dynamic e) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onError: $message code: $code exception: $e");
    }

    Future<void> onEvent(PusherEvent event) async {
      print("onEvent chauffeur 3: ${jsonDecode(event.data).toString()}");

      if (jsonDecode(event.data.toString())['data']['event'].toString() ==
              'reservation-annuler' ||
          jsonDecode(event.data.toString())['data']['event'].toString() ==
              'reservation-accepted') {
        print(
            ' ..................................................${jsonDecode(event.data.toString())['data']['data']}');
        try {
          widget.reservation.AllClient.removeWhere((trip) =>
              trip.id ==
              jsonDecode(event.data.toString())['data']['data']['id']
                  .toString());
        } catch (e) {}
        widget.rebuild();
        Future.delayed(const Duration(seconds: 2), () {
          widget.rebuild();
        });
      } else {
        try {
          if (jsonDecode(event.data)?['data']?['data'] != null) {
            String idToRemove = jsonDecode(event.data.toString())['data']
                    ['data']['id']
                .toString();

// Check if there is a reservation with the same ID
            bool reservationExists = widget.reservation.AllClient
                .any((trip) => trip.id == idToRemove);
            if (!reservationExists && widget.reservation.inside == 0) {
              widget.reservation.AllClient.add(Trip.fromJson(
                  jsonDecode(event.data)?['data']?['data'], "pusher nadi"));
              print("zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz 2");
              final prefs = await SharedPreferences.getInstance();

              String? token = prefs.getString('token2');
              if (token.toString().length > 10) {
                widget.showdialog(Trip.fromJson(
                    jsonDecode(event.data)?['data']?['data'], "pusher nadi"));
              }
            }
          } else if (jsonDecode(event.data['id']) != null) {
            widget.reservation.AllClient.removeWhere(
                (trip) => trip.id == jsonDecode(event.data)['id'].toString());
          }
        } catch (e) {
          print('Error rr: $e');
        }
      }
    }

    void onSubscriptionError(String message, dynamic e) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onSubscriptionError: $message Exception: $e");
    }

    void onDecryptionFailure(String event, String reason) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onDecryptionFailure: $event reason: $reason");
    }

    void onMemberAdded(String channelName, PusherMember member) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onMemberAdded: $channelName user: $member");
    }

    void onMemberRemoved(String channelName, PusherMember member) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onMemberRemoved: $channelName user: $member");
    }

    void onSubscriptionCount(String channelName, int subscriptionCount) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print(
          "onSubscriptionCount: $channelName subscriptionCount: $subscriptionCount");
    }

    void onSubscriptionSucceeded(String channelName, dynamic data) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("onSubscriptionSucceeded: $channelName data: $data");
      final me = pusherAnnuler.getChannel(channelName)?.me;
      print("Me: $me");
    }

    try {
      await pusherAnnuler.init(
        apiKey: "3ca89d3509f73d9722da",
        cluster: "mt1",
        onConnectionStateChange: onConnectionStateChange,
        onError: onError,
        onSubscriptionSucceeded: onSubscriptionSucceeded,
        onEvent: onEvent,
        onSubscriptionError: onSubscriptionError,
        onDecryptionFailure: onDecryptionFailure,
        onMemberAdded: onMemberAdded,
        onMemberRemoved: onMemberRemoved,
        onSubscriptionCount: onSubscriptionCount,
      );
      await pusherAnnuler.subscribe(channelName: 'reservation-annuler');
      await pusherAnnuler.connect();
    } catch (e) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("error in initialization: $e");
    }
  }

  ////////////////////////////// Pusher Terminer //////////////////////////////

  Future reservation_accepted() async {
    Pusher_accepted = PusherChannelsFlutter.getInstance();

    void acceptedConnectionStateChange(
        dynamic currentState, dynamic previousState) {
      print("Connection Terminer: $currentState");
    }

    void acceptedonError(String message, int? code, dynamic e) {
      print("onError Terminer : $message code: $code exception: $e");
    }

    voidacceptedonEvent(PusherEvent event) async {
      print("onEvent chauffeur 2: ${jsonDecode(event.data).toString()}");

      if (jsonDecode(event.data.toString())['data']['event'].toString() ==
              'reservation-annuler' ||
          jsonDecode(event.data.toString())['data']['event'].toString() ==
              'reservation-accepted') {
        print(
            ' ..................................................${jsonDecode(event.data.toString())['data']['data']}');
        try {
          widget.reservation.AllClient.removeWhere((trip) =>
              trip.id ==
              jsonDecode(event.data.toString())['data']['data']['id']
                  .toString());
          print("deleted ...................................................");
        } catch (e) {
          print(
              ' .................................................. Error: $e');
        }
        widget.rebuild();
        Future.delayed(const Duration(seconds: 2), () {
          widget.rebuild();
        });
      } else {
        try {
          if (jsonDecode(event.data)?['data']?['data'] != null) {
            String idToRemove = jsonDecode(event.data.toString())['data']
                    ['data']['id']
                .toString();

// Check if there is a reservation with the same ID
            bool reservationExists = widget.reservation.AllClient
                .any((trip) => trip.id == idToRemove);
            if (!reservationExists && widget.reservation.inside == 0) {
              widget.reservation.AllClient.add(Trip.fromJson(
                  jsonDecode(event.data)?['data']?['data'], "pusher nadi"));
              print("zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz 2");
              final prefs = await SharedPreferences.getInstance();

              String? token = prefs.getString('token2');
              if (token.toString().length > 10) {
                widget.showdialog(Trip.fromJson(
                    jsonDecode(event.data)?['data']?['data'], "pusher nadi"));
              }
            }
          } else if (jsonDecode(event.data['id']) != null) {
            widget.reservation.AllClient.removeWhere(
                (trip) => trip.id == jsonDecode(event.data)['id'].toString());
          }
        } catch (e) {
          print('Error rr: $e');
        }
      }
    }

    void TermineronSubscriptionError(String message, dynamic e) {
      print("onSubscriptionError Terminer: $message Exception: $e");
    }

    void TermineronDecryptionFailure(String event, String reason) {
      print("onDecryptionFailure Terminer: $event reason: $reason");
    }

    void TermineronMemberAdded(String channelName, PusherMember member) {
      print("onMemberAdded Terminer: $channelName user: $member");
    }

    void TermineronMemberRemoved(String channelName, PusherMember member) {
      print("onMemberRemoved Terminer: $channelName user: $member");
    }

    void TermineronSubscriptionCount(
        String channelName, int subscriptionCount) {
      print(
          "onSubscriptionCount Terminer: $channelName subscriptionCount: $subscriptionCount");
    }

    void TermineronSubscriptionSucceeded(String channelName, dynamic data) {
      print("onSubscriptionSucceeded Terminer: $channelName data: $data");
      final me = Pusher_accepted.getChannel(channelName)?.me;
      print("Me: $me");
    }

    try {
      await Pusher_accepted.init(
        apiKey: "3ca89d3509f73d9722da",
        cluster: "mt1",
        onConnectionStateChange: acceptedConnectionStateChange,
        onError: acceptedonError,
        onSubscriptionSucceeded: TermineronSubscriptionSucceeded,
        onEvent: voidacceptedonEvent,
        onSubscriptionError: TermineronSubscriptionError,
        onDecryptionFailure: TermineronDecryptionFailure,
        onMemberAdded: TermineronMemberAdded,
        onMemberRemoved: TermineronMemberRemoved,
        onSubscriptionCount: TermineronSubscriptionCount,
      );
      await Pusher_accepted.subscribe(channelName: 'reservation-accepted');
      await Pusher_accepted.connect();
    } catch (e) {
      print("error in initialization: $e");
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

  Future<void> fetchSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      valdie = prefs.getString('valide2');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        rideDraggableSheet(), // This is the draggable sheet
        // positionedConfirmationSheet(context), // This is the confirmation sheet
      ],
    );
  }

  Positioned positionedConfirmationSheet(BuildContext context) {
    return Positioned(
      bottom: (-widget._percentage * BOTTOM_SHEET_HEIGHT) > 0
          ? 0
          : (-widget._percentage * BOTTOM_SHEET_HEIGHT),
      left: 0,
      right: 0,
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          children: [
            // payment method
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.credit_card,
                    color: AppColors.primaryGreenDark,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () {
                    // display bottom sheet
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (BuildContext context) {
                        return StatefulBuilder(
                          builder:
                              (BuildContext context, StateSetter setState) {
                            return Wrap(
                              children: [
                                Container(
                                  width: double.infinity,
                                  color: Colors.white,
                                  child: Column(
                                    children: [
                                      // mojannah wallet
                                      mojannahWallet(setState),
                                      // cash payment
                                      cashPayment(setState),
                                      // credit card
                                      creditCard(setState),

                                      // add card
                                      addCard(),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            translate('Espèces'),
                            style: TextStyle(
                              fontSize: FontSizes.large,
                              fontWeight: FontWeight.w900,
                              color: Colors.grey.shade900,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: AppColors.primaryGreenDark,
                          ),
                        ],
                      ),
                      Text(
                        translate('Trajet estimé'),
                        style: TextStyle(
                          fontSize: FontSizes.medium,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextButton(
                onPressed: () async {
                  /*     bool success = await widget.reservation
                      .callDemandeClientPourReservation();
                  if (success) {
                    widget.onCarSelected();
                  } else {
                    showSnackbar(context, "missing data");
                  }*/
                },
                style: BtnStyles.primaryBtn(),
                child: Text(
                  translate('Confirm Ride'),
                  style: const TextStyle(
                    fontSize: FontSizes.large,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget creditCard(StateSetter setState) {
    return Container(
      color: Colors.grey.shade200.withOpacity(0.3),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Container(
            // padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SvgPicture.asset(
              'assets/images/logos/mastercard.svg',
              width: 30,
            ),
          ),
        ),
        title: Text(
          '**** 4579',
          style: TextStyle(
            fontSize: FontSizes.large,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade800,
          ),
        ),
        trailing: Transform.scale(
          scale: 1.2,
          child: Radio(
            value: card,
            groupValue: true,
            onChanged: (bool? value) {
              setState(() {
                espece = false;
                _walletIsSelected = false;
                card = true;
              });
              // widget.reservation.methode = '1';
            },
            activeColor: AppColors.primaryGreenDark,
          ),
        ),
      ),
    );
  }

  Widget addCard() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AddCardScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        width: double.infinity,
        height: 50,
        color: Colors.white,
        child: Row(
          children: [
            const Icon(
              Icons.add,
              color: AppColors.primaryGreenDark,
            ),
            const SizedBox(width: 10),
            Text(
              translate('Add Card'),
              style: const TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryGreenDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Container cashPayment(StateSetter setState) {
    return Container(
      color: Colors.grey.shade200.withOpacity(0.3),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.money,
            color: AppColors.primaryGreenDark,
            size: 30,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              translate('Espèces (Cash)'),
              style: TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
            Text(
              translate('Payer en espèces'),
              style: TextStyle(
                fontSize: FontSizes.small,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        trailing: Transform.scale(
          scale: 1.2,
          child: Radio(
            value: espece,
            groupValue: true,
            onChanged: (bool? value) {
              setState(() {
                espece = true;
                _walletIsSelected = false;
                card = false;
              });
              // widget.reservation.methode = '3';
            },
            activeColor: AppColors.primaryGreenDark,
          ),
        ),
      ),
    );
  }

  Widget mojannahWallet(StateSetter setState) {
    return Container(
      color: Colors.grey.shade200.withOpacity(0.7),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.account_balance_outlined,
            color: AppColors.primaryGreenDark,
            size: 30,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              translate('Solde Mo Jannah'),
              style: TextStyle(
                fontSize: FontSizes.large,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
            Text(
              translate('Utilisez d\'abord le crédit'),
              style: TextStyle(
                fontSize: FontSizes.small,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        trailing: Container(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text(
                'MAD 0',
                style: TextStyle(
                  fontSize: FontSizes.large,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryGreenDark,
                ),
              ),
              const SizedBox(width: 5),
              Switch(
                value: _walletIsSelected,
                onChanged: (bool value) {
                  setState(() {
                    espece = false;
                    _walletIsSelected = value;
                    card = false;
                  });
                  //  widget.reservation.methode = '2';
                },
                activeColor: AppColors.primaryGreenDark,
                inactiveThumbColor: AppColors.primaryGreenDark.withOpacity(0.8),
                inactiveTrackColor: Colors.white,
                activeTrackColor: Colors.green.shade100,
                trackOutlineColor:
                    MaterialStateColor.resolveWith((Set<MaterialState> states) {
                  return Colors.transparent;
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int cvariabale = 5;
  DraggableScrollableSheet rideDraggableSheet() {
    return DraggableScrollableSheet(
      controller: widget._selectCarSheetController,
      key: const ValueKey(3),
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
          child: (golive2 == '0' || golive2 == '1') && (building == '0')
              ? const SizedBox(
                  width: 50,
                  height: 50,
                  child: Center(
                    child: CircularProgressIndicator(
                      // Show loading indicator when isLoading is true
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.green), // Use your desired color
                    ),
                  ),
                )
              : Column(
                  children: [
                    // this is the drag handle
                    const DragHandle(),
                    //    const SizedBox(height: 10),
                    // this is the search bar
                    RadiationZoneDialog(
                      reservation: widget.reservation,
                      onSelect: (int selectedSeats) {
                        widget.onCarSelected();
                        widget.reservation.radiat = selectedSeats;
                      },
                    ),

                    Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal:
                                MediaQuery.of(context).size.width * 0.05),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.8,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              if (valdie == "1") {
                                Future.delayed(const Duration(seconds: 10), () {
                                  if (probleme) {
                                    _showErrorDialog(context);
                                  }
                                });
                                try {
                                  if (await canAccessLocation()) {
                                    await GoogleSignInHandler().updateradiation(
                                        widget.reservation.radiat);
                                    String? defaultCar;
                                    final prefs =
                                        await SharedPreferences.getInstance();
                                    defaultCar = prefs.getString('default_car');
                                    print(
                                        "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
                                    print(defaultCar);
                                    if (defaultCar.toString() != 'null' &&
                                        defaultCar != '0' &&
                                        defaultCar != '') {
                                      widget.reservation.selected_car = widget
                                          .reservation.allcards
                                          .firstWhere((element) =>
                                              element.id.toString() ==
                                              defaultCar);
                                      final prefs =
                                          await SharedPreferences.getInstance();
                                      const storage = FlutterSecureStorage();

                                      // Write data securely
                                      await storage.write(
                                          key: 'golive2', value: '1');
                                      prefs.setString('radiat',
                                          widget.reservation.radiat.toString());
                                      widget.onCarSelected();
                                      widget.goinglive('1');
                                      widget.reservation.islive = true;

                                      reservation_accepted();
                                      reservation_annuler();
                                      connectAndDisconnectChauffeur();
                                      probleme = false;
                                    } else {
                                      probleme = false;

                                      _showCongratulatoryDialog(context);
                                    }
                                  } else {
                                    probleme = false;

                                    // showAllTimePermissionDialog(context);
                                  }
                                } catch (e) {
                                  probleme = false;

                                  Fluttertoast.showToast(
                                    msg: e.toString(),
                                    toastLength: Toast.LENGTH_LONG,
                                    gravity: ToastGravity.BOTTOM,
                                    timeInSecForIosWeb: 3,
                                    backgroundColor: Colors.red,
                                    textColor: Colors.white,
                                  );
                                }
                              }
                            },
                            style: valdie == "1"
                                ? BtnStyles.primaryBtn()
                                : BtnStyles.ghostBtn(),
                            icon: const Icon(Icons.radar),
                            label: Text(translate(valdie == "1"
                                ? 'Go live'
                                : 'attends verification')),
                          ),
                        )),
                    const SizedBox(
                      height: 15,
                    ),
                  ],
                ),
        );
      },
    );
  }

  Future<bool> canAccessLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse ||
        permission == LocationPermission.unableToDetermine);
  }

  void showAllTimePermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          content: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/icons/dahiol.png',
                  height: 150,
                  width: 150,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 16),
                Text(
                  translate('Mettre à jour les paramètres de localisation'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  translate(
                      "Autorisez-nous à accéder à votre emplacement en permanence afin que nous puissions continuer à recommander des chauffeurs à proximité"),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(translate('Refuser')),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                /* Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => HomeScreen()),
                );*/
                await openAppSettings();
              },
              child: Text(translate('Autoriser')),
            ),
          ],
        );
      },
    );
  }

  showinfo() {
    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: 'Compte inactif',
        message: 'Votre compte est en vérification',
        contentType: ContentType.warning,
        color: const Color.fromARGB(255, 224, 204, 24),
      ),
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  int selected = -1;
  SizedBox rideListBox() {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                translate('Select your car'),
                style: TextStyle(
                  fontSize: FontSizes.x3Large,
                  fontWeight: FontWeight.w900,
                  color: Colors.grey.shade900,
                ),
              ),
              const SizedBox(height: 10),
              // this is the list of cars types available
              Column(
                children: widget.reservation.allcards.isEmpty
                    ? [
                        const SizedBox(width: double.infinity),
                        /* Image.asset(
                          'assets/images/icons/Screenshot 2024-04-05 122247-Photoroom.png-Photoroom.png',
                          width: 150,
                        ),*/
                        const SizedBox(height: 40),
                        Text(
                          translate("Aucune voiture trouvée"),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const ProfileScreen()),
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const RideListPage()),
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const CreateCar(
                                        parameter: true,
                                      )),
                            );
                          },
                          style: BtnStyles.primaryBtn(),
                          icon: const Icon(Icons.add),
                          label: Text(translate('Cree une voiture')),
                        ),
                      ]
                    : widget.reservation.allcards
                        .where((item) => item.valid != 0)
                        .map((item) {
                        int index = widget.reservation.allcards.indexOf(item);
                        bool isSelected = index == selected;
                        return carOption(isSelected, index, item);
                      }).toList(),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget carOption(bool isSelected, int index, Car item) {
    return GestureDetector(
        onTap: () {
          widget.reservation.selected_car = item;
          setState(() {
            selected = index;
          });
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryGreenDark.withOpacity(0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color:
                  AppColors.primaryGreenDark.withOpacity(isSelected ? 1 : 0.1),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // this is the car icon
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Image(
                  image: NetworkImage(item.imageUrl),
                ),
              ),
              const SizedBox(width: 10),
              // this is the car details
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${item.constructorName} , ${item.model}",
                    style: TextStyle(
                      fontSize: FontSizes.large,
                      fontWeight: FontWeight.w900,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.matricule,
                    style: TextStyle(
                      fontSize: FontSizes.medium,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // this is the car price
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "",
                    style: TextStyle(
                      fontSize: FontSizes.large,
                      fontWeight: FontWeight.w900,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${item.numberOfSeats} seats',
                    style: TextStyle(
                      fontSize: FontSizes.medium,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ));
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
                    'assets/images/icons/young-boy-giving-feedback-on-the-car-service-vector-Photoroom.png-Photoroom.png', // Replace with your image asset path
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    translate('Aucune voiture choisie'),
                    style: const TextStyle(
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    translate('Crée une voiture maintenant'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const RideListPage()),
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

  void _showErrorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20.0)),
          ),
          title: const Row(
            children: [
              Icon(Icons.error, color: Colors.red),
              SizedBox(width: 10),
              Text('Error'),
            ],
          ),
          content: const Text(
            "Une erreur s'est produite pendant votre traitement, veuillez recharger la carte.",
            style: TextStyle(fontSize: 16),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              child: const Text('Reload'),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomeScreen(
                      comesfromjail: false,
                    ),
                  ),
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }
}
