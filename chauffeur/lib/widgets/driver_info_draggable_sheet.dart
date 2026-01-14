import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/screens/trajets_details_screen.dart';
import 'package:chauffeur/screens/trajets_screen.dart';
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:chauffeur/widgets/bottom_select_sheet.dart';
import 'package:chauffeur/widgets/emergencyButoon.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:chauffeur/utils/constants/sizes.dart';
import 'package:chauffeur/widgets/c_divider.dart';
import 'package:chauffeur/widgets/drag_handle.dart';
import 'package:chauffeur/widgets/menu_item.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

class DriverInfoDraggableSheet extends StatefulWidget {
  DriverInfoDraggableSheet(
      {super.key,
      required this.reservation,
      required DraggableScrollableController driverInfoSheetController})
      : _driverInfoSheetController = driverInfoSheetController;

  final DraggableScrollableController _driverInfoSheetController;
  ReservationHandler reservation;

  @override
  State<DriverInfoDraggableSheet> createState() =>
      _DriverInfoDraggableSheetState();
}

class _DriverInfoDraggableSheetState extends State<DriverInfoDraggableSheet> {
  bool showFindingDriver = true;
  Timer? _timer;
  Timer? _timer3;
  bool cancel = true;
  String time = "";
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

  final pusher = PusherChannelsFlutter.getInstance();

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    startTimer();
    terminer();
    /* _timer = Timer.periodic(Duration(seconds: 5), (timer) async {
      String result = await widget.reservation.fetchReservationstates();

      if (result == 'A') {
        CancelDialog(context);
        _timer?.cancel();
      } else if (result == 'T') {
        setState(() {
          cancel = false;
        });
      }
    });*/
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer3?.cancel();
    pusher.unsubscribe(channelName: 'reservation-annuler');
    pusher.disconnect();
    super.dispose();
  }

  Timer? _timerw;

  void _startTimer() {
    // Ensure the timer is canceled before starting a new one
    _cancelTimer();

    // Start the timer
    _timerw = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (widget.reservation.timerStarted > 0) {
        setState(() {
          widget.reservation.timerStarted--;
        });
      } else {
        // Stop the timer when counter reaches 0
        _cancelTimer();
      }
    });
  }

  void _cancelTimer() {
    if (_timerw != null) {
      _timerw!.cancel();
      _timerw = null;
    }
  }

  void startTimer() async {
    Timer(const Duration(seconds: 2), () async {
      await executeCode();
    });

    // Then start the timer to execute every 60 seconds
    _timer3 = Timer.periodic(const Duration(seconds: 20), (timer) async {
      await executeCode();
    });
  }

  Future<void> executeCode() async {
    if (widget.reservation.SelectedClient != null) {
      Location location = Location();
      LocationData locationData = await location.getLocation();

      LatLng userLocation = LatLng(
        locationData.latitude!,
        locationData.longitude!,
      );

      String temp = await widget.reservation.calculateTravelTime(
        apiKey: distanceApiKey,
        destination: LatLng(
          widget.reservation.SelectedClient!.departlat,
          widget.reservation.SelectedClient!.departlong,
        ),
        origin: userLocation,
      );

      double distance = calculateDistance(
          userLocation.latitude,
          userLocation.longitude,
          widget.reservation.SelectedClient!.departlat,
          widget.reservation.SelectedClient!.departlong);
      if (distance >= 0.3 && widget.reservation.timerStarted == 120) {
        _timerw = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (widget.reservation.timerStarted > 0) {
            setState(() {
              widget.reservation.timerStarted--;
            });
            print(
                "---------------------------------we${widget.reservation.timerStarted}");
          } else {
            _cancelTimer();
          }
        });
      } else if (distance < 0.3 && widget.reservation.inside == 0) {
        print("seconde time brother");
        widget.reservation.inside = 1;
        widget.reservation.timerStarted = 120;
        _startTimer();
        await widget.reservation.EnterZone();
        SharedPreferences prefs = await SharedPreferences.getInstance();

        const storage = FlutterSecureStorage();

        String defaultMap =
            await storage.read(key: 'default_map') ?? 'Majanah Map';
        if (defaultMap == 'waze' && widget.reservation.mapshown == false) {
          launchWaze();
        }
      }
      setState(() {
        time = temp;
      });
    }
    setState(() {});
  }

  void launchWaze() async {
    Uri uri = Uri.parse(
        'waze://?ll=${widget.reservation.SelectedClient!.departlat},${widget.reservation.SelectedClient!.departlong}');
    Uri fallbackUri = Uri.parse(
        'https://waze.com/ul?ll=${widget.reservation.start_traject == '0' ? widget.reservation.SelectedClient!.departlat : widget.reservation.SelectedClient!.arrivlat},${widget.reservation.start_traject == '0' ? widget.reservation.SelectedClient!.departlong : widget.reservation.SelectedClient!.arrivelong}&navigate=yes'); //&navigate=yes

    try {
      bool launched = await launch(fallbackUri.toString(),
          forceSafariVC: false, forceWebView: false);
      if (!launched) {
        await launch(fallbackUri.toString(),
            forceSafariVC: false, forceWebView: false);
      }
    } catch (e) {
      await launch(fallbackUri.toString(),
          forceSafariVC: false, forceWebView: false);
    }
  }

  Future terminer() async {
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
      print("onEvent: $event");
      print("client id: ${widget.reservation.SelectedClient!.id}");
      print(
          "reservation id: ${jsonDecode(event.data.toString())['data']['data']['id'].toString()}");
      if (widget.reservation.SelectedClient != null &&
          jsonDecode(event.data.toString())['data']['data']['id'].toString() ==
              widget.reservation.SelectedClient!.id &&
          jsonDecode(event.data.toString())['data']['data']['status']
                  .toString() ==
              'annuler' &&
          jsonDecode(event.data.toString())['data']['event'].toString() ==
              'reservation-annuler') {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        print("Iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii");
        print(jsonDecode(event.data.toString())['data']['data']['chauffeur']
            ['account']['solde']);
        print("fffffffffffffffffffffffffff 11" +
            jsonDecode(event.data.toString())['data']['data']['chauffeur']
                ['account']['solde']);
        prefs.setString(
            'solde2',
            jsonDecode(event.data.toString())['data']['data']['chauffeur']
                ['account']['solde']);
        GetSolde();
        await widget.reservation.fetchReservationstates();
        CancelDialog(context,
            jsonDecode(event.data.toString())['data']['event'].toString());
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
      final me = pusher.getChannel(channelName)?.me;
      print("Me: $me");
    }

    try {
      await pusher.init(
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
      await pusher.subscribe(channelName: 'reservation-annuler');
      await pusher.connect();
    } catch (e) {
      print(
          "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print("error in initialization: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: widget._driverInfoSheetController,
      key: const ValueKey(3),
      initialChildSize: SHEET_HEIGHT + SHEET_CAR_DIFFERENCE,
      minChildSize: SHEET_HEIGHT + SHEET_CAR_DIFFERENCE,
      snapSizes: const [SHEET_HEIGHT + SHEET_CAR_DIFFERENCE, 1],
      snap: true,
      snapAnimationDuration: const Duration(milliseconds: 200),
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              const DragHandle(),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Container(
                    color: Colors.grey.shade100,
                    width: double.infinity,
                    child: Column(
                      children: [
                        driverInfoWidget(widget.reservation.SelectedClient),
                        const SizedBox(height: 10),
                        departureAndDestinationWidget(),
                        const SizedBox(height: 10),
                        trajetInfoWidget(),
                        const SizedBox(height: 10),
                        manageRideWidget(
                            context, widget.reservation.SelectedClient),
                      ],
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

  String? selectedCancellationReason = 'Changement de plans';

  Widget driverInfoWidget(Trip? driver) {
    if (driver == null) {
      return const SizedBox();
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.reservation.step < 5)
            Text(
              translate('Arrivée dans ') + (time == '' ? '...' : time),
              style: const TextStyle(
                fontSize: 20, // Assuming FontSizes.x2Large is 20
                fontWeight: FontWeight.w800,
              ),
            ),
          if (widget.reservation.step >= 5)
            Text(
              translate('Enjoy your ride '),
              style: const TextStyle(
                fontSize: 20, // Assuming FontSizes.x2Large is 20
                fontWeight: FontWeight.w800,
              ),
            ),
          driverInfo(driver),
          const SizedBox(height: 10),
          if (widget.reservation.start_traject == '0')
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  Location location = Location();
                  LocationData locationData = await location.getLocation();

                  LatLng userLocation = LatLng(
                    locationData.latitude!,
                    locationData.longitude!,
                  );

                  double distance = calculateDistance(
                      userLocation.latitude,
                      userLocation.longitude,
                      widget.reservation.SelectedClient!.departlat,
                      widget.reservation.SelectedClient!.departlong);
                  if (distance < 0.31) {
                    await widget.reservation.StartTraject();
                    setState(() {});
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();

                    const storage = FlutterSecureStorage();

                    String defaultMap =
                        await storage.read(key: 'default_map') ?? 'Majanah Map';
                    if (defaultMap == 'waze') {
                      launchWaze();
                    }
                  } else {
                    Fluttertoast.showToast(
                      msg: "Vous devez être à moins de 300m",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                      timeInSecForIosWeb: 1,
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                      fontSize: 16.0,
                    );
                  }
                },
                style: /*widget.reservation.inside == 0
                    ? BtnStyles.ghostBtn()
                    : */
                    BtnStyles.primaryBtn(),
                icon: const Icon(Icons.start),
                label: Text(translate('Commencer le trajet')),
              ),
            ),
          if (widget.reservation.start_traject == '1')
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showCongratulatoryDialog(context);
                  widget.reservation
                      .changestep(5, translate("Coluter la reservation"));
                },
                style: BtnStyles.primaryBtn(),
                icon: const Icon(Icons.check),
                label: Text(translate('Cloture la reservation')),
              ),
            ),
          const SizedBox(height: 10),
          const Divider(),
        ],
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
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    translate('Congratulations!'),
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
                    translate('You have arrived'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  onPressed: () async {
                    await widget.reservation.EndReservation();
                    widget.reservation.currentSheet = BottomSheetType.selectCar;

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

  Widget driverInfo(Trip driver) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(children: [
        Row(
          children: [
            CircleAvatar(
              radius: 30,
              foregroundColor: Colors.white,
              backgroundColor: Colors.white,
              backgroundImage: NetworkImage(driver.image),
            ),
            const SizedBox(width: 10),
            SizedBox(
                width: MediaQuery.of(context).size.width * 0.4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.username,
                      style: const TextStyle(
                        fontSize: 16, // Assuming FontSizes.medium is 16
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Icon(Icons.person, color: Colors.grey), // Icon
                        const SizedBox(width: 4), // Spacer
                        Text(
                          driver.NuberPeople + translate(" personnes"),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Icon(Icons.directions_car,
                            color: Colors.grey), // Icon
                        const SizedBox(width: 4), // Spacer
                        Text(
                          "${(double.parse(widget.reservation.distance.toString()) / 1000).toStringAsFixed(1)} km",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                )),
            const Spacer(),
            Row(
              children: [
                GestureDetector(
                  onTap: () async {
                    String url = 'tel:+${driver.phone}';
                    // Construct the tel: URL with the phone number

                    try {
                      await launchUrl(Uri.parse(url));
                    } catch (e) {
                      throw 'Could not launch $url';
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 5,
                    ),
                    child: Icon(
                      Icons.phone,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                GestureDetector(
                  onTap: () async {
                    String url = 'https://wa.me/${driver.phone}';
                    try {
                      await launchUrl(Uri.parse(url));
                    } catch (e) {
                      throw 'Could not launch $url';
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 5,
                    ),
                    child: Image.asset(
                      'assets/images/icons/whatsapp.png',
                      color: Colors.white,
                      width: 20,
                      height: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ]),
    );
  }

  Widget manageRideWidget(BuildContext context, Trip? driver) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              translate('Gérer le trajet').toUpperCase(),
              style: const TextStyle(
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.w800,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(height: 10),
          /* const MenuItem(
            icon: CupertinoIcons.share,
            title: 'Partager le trajet',
          ),
          const CDivider(),*/
          MenuItem(
            onTap: () async {
              String url = 'tel:+${driver!.phone}';
              // Construct the tel: URL with the phone number

              try {
                await launchUrl(Uri.parse(url));
              } catch (e) {
                throw 'Could not launch $url';
              }
            },
            icon: CupertinoIcons.phone,
            title: translate('Contacter le client'),
          ),
          /*  if (cancel &&
              widget.reservation.timerStarted < 120 &&
              widget.reservation.timerStarted > 0)
            const CDivider(),
          if (cancel &&
              widget.reservation.timerStarted < 120 &&
              widget.reservation.timerStarted > 0 &&
              widget.reservation.inside == 1)
            MenuItem(
              onTap: () async {},
              icon: CupertinoIcons.xmark,
              title:
                  "${widget.reservation.timerStarted.toStringAsFixed(0)}s En attend",
            ),
          if (cancel &&
                  (widget.reservation.timerStarted == 0 &&
                      widget.reservation.inside == 1) ||
              (widget.reservation.timerStarted > 0 &&
                  widget.reservation.inside == 0))
            const CDivider(),
          if (cancel &&
                  (widget.reservation.timerStarted == 0 &&
                      widget.reservation.inside == 1) ||
              (widget.reservation.timerStarted > 0 &&
                  widget.reservation.inside == 0))*/
          const CDivider(),
          MenuItem(
            icon: CupertinoIcons.xmark,
            title: translate('Annuler le trajet'),
            onTap: () {
              showModalBottomSheet(
                isScrollControlled:
                    true, // Ensure that the sheet occupies the full screen
                context: context,
                builder: (context) {
                  final TextEditingController cancellationReasonController =
                      TextEditingController();

                  return SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Close button icon
                          Row(
                            children: [
                              const Spacer(),
                              IconButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                icon: const Icon(Icons.close),
                                style:
                                    BtnStyles.iconBtn(paddingX: 5, paddingY: 5),
                              ),
                            ],
                          ),
                          const Icon(
                            Icons.do_disturb,
                            color: Colors.red,
                            size: 70,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            translate(
                                "Êtes-vous sûr(e) de vouloir supprimer cet élément ?"),
                            style: const TextStyle(
                              fontSize: FontSizes.x3Large,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          // light text
                          const SizedBox(height: 10),
                          Text(
                            translate(
                                'We know that you are in a hurry, but please take a moment the driver is on his way to you.'),
                            style: const TextStyle(
                              fontSize: FontSizes.medium,
                              fontWeight: FontWeight.w400,
                              color: Colors.black54,
                            ),
                          ),
                          const CDivider(
                            marginY: 20,
                            paddingX: 0,
                          ),
                          DropdownButtonFormField<String>(
                            value: selectedCancellationReason,
                            onChanged: (String? newValue) {
                              setState(() {
                                selectedCancellationReason = newValue;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: translate("Cause d'annulation"),
                              hintStyle: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey.shade600,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 20),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: const OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide:
                                    BorderSide(color: Colors.red.shade900),
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(8)),
                              ),
                              prefixIcon: Icon(
                                Icons.person_outline,
                                size: 28,
                                color: Colors.red.shade900,
                              ),
                            ),
                            items: <String>[
                              'Changement de plans',
                              'Trouvé un moyen de transport alternatif',
                              'Retard ou longue attente',
                              'Situations d\'urgence',
                              'Emplacement de prise en charge incorrect',
                              'Préoccupations concernant le tarif',
                              'Préoccupations liées au conducteur',
                              'Problèmes techniques',
                              'Indisponibilité du type de véhicule souhaité',
                              'Mauvais temps',
                              'Changement de circonstances',
                              'Obstacles imprévus',
                            ].map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                  value: value,
                                  child: SizedBox(
                                    width:
                                        MediaQuery.of(context).size.width * 0.7,
                                    child: Text(
                                      translate(value),
                                      style: const TextStyle(fontSize: 16),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ));
                            }).toList(),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                await widget.reservation.annuleReservation(
                                    selectedCancellationReason ??
                                        translate('aucun raison choisi'));
                                widget.reservation.currentSheet =
                                    BottomSheetType.selectCar;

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
                              style: BtnStyles.btnDanger(),
                              child: Text(translate("Oui, annuler le trajet")),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // no keep ride btn
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              style: BtnStyles.ghostBtn(),
                              child:
                                  Text(translate("Non, conserver le trajet")),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          MenuItem(
            icon: Icons.local_police,
            title: translate("Appel urgence"),
            onTap: () {
              showModalBottomSheet(
                isScrollControlled:
                    true, // Ensure that the sheet occupies the full screen
                context: context,
                builder: (context) {
                  final TextEditingController cancellationReasonController =
                      TextEditingController();

                  return SingleChildScrollView(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Close button icon
                          Row(
                            children: [
                              const Spacer(),
                              IconButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                icon: const Icon(Icons.close),
                                style:
                                    BtnStyles.iconBtn(paddingX: 5, paddingY: 5),
                              ),
                            ],
                          ),
                          const Center(
                              child: Icon(
                            Icons.local_police_rounded,
                            color: Colors.red,
                            size: 70,
                          )),
                          const SizedBox(height: 10),
                          Center(
                              child: Text(
                            translate("Appel d'Urgence"),
                            style: const TextStyle(
                              fontSize: FontSizes.x3Large,
                              fontWeight: FontWeight.w900,
                            ),
                          )),
                          // light text

                          const CDivider(
                            marginY: 20,
                            paddingX: 0,
                          ),
                          EmergencyCallButton(
                            bordercolor: Colors.red,
                            color: Colors.grey[200]!,
                            icon: Icons.local_police,
                            text: translate("Police"),
                            phoneNumber: '123456789',
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          EmergencyCallButton(
                            bordercolor: Colors.red,
                            color: Colors.grey[200]!,
                            icon: Icons.local_fire_department,
                            text: translate("Pompiers"),
                            phoneNumber: '123456789',
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          EmergencyCallButton(
                            bordercolor: Colors.red,
                            color: Colors.grey[200]!,
                            icon: Icons.local_hospital,
                            text: translate("Service d'Assistance"),
                            phoneNumber: '123456789',
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              style: BtnStyles.ghostBtn(),
                              child: Text(translate("Annuler")),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget trajetInfoWidget() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              translate('Trajet info').toUpperCase(),
              style: const TextStyle(
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.w800,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(
              Icons.directions_car,
              color: AppColors.primaryGreenDark,
            ),
            title: Text(widget.reservation.selected_car?.catname ?? ''),
          ),
          const CDivider(),
          ListTile(
            leading: const Icon(
              Icons.attach_money,
              color: AppColors.primaryGreenDark,
            ),
            title: Text(translate("Prix du trajet")),
            trailing: Text(
              "${translate(widget.reservation.Price ?? '')} Dh",
              style: const TextStyle(
                color: AppColors.primaryGreenDark,
                fontWeight: FontWeight.w800,
                fontSize: FontSizes.large,
              ),
            ),
          ),
          if (widget.reservation.PromotionnalPrice != 'null')
            ListTile(
              leading: const Icon(
                Icons.local_offer,
                color: AppColors.primaryGreenDark,
              ),
              title: Text(translate("Prix payé par le client")),
              trailing: Text(
                '${double.parse(widget.reservation.PromotionnalPrice).toStringAsFixed(2)} MAD',
                style: const TextStyle(
                  color: AppColors.primaryGreenDark,
                  fontWeight: FontWeight.w800,
                  fontSize: FontSizes.large,
                ),
              ),
            ),
          ListTile(
            leading: const Icon(
              Icons.credit_card,
              color: AppColors.primaryGreenDark,
            ),
            title: Text(translate("Mode de paiement")),
            trailing: Text(
              /* choseTest(*/ widget.reservation.SelectedClient?.payment ??
                  '...' /*)*/,
              style: const TextStyle(
                color: AppColors.primaryGreenDark,
                fontWeight: FontWeight.w800,
                fontSize: FontSizes.large,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.timelapse,
              color: AppColors.primaryGreenDark,
            ),
            title: Text("${translate('Durée')} "),
            trailing: Text(
              "${widget.reservation.SelectedClient?.duration.toString() ?? ''} min",
              style: const TextStyle(
                color: AppColors.primaryGreenDark,
                fontWeight: FontWeight.w800,
                fontSize: FontSizes.large,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget departureAndDestinationWidget() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Stepper(
            connectorThickness: 2,
            physics: const NeverScrollableScrollPhysics(),
            connectorColor: MaterialStateColor.resolveWith((states) {
              return Colors.grey.shade300;
            }),
            currentStep: 0,
            margin: const EdgeInsets.symmetric(vertical: 0),
            controlsBuilder: (context, details) {
              return Container();
            },
            stepIconBuilder: (stepIndex, stepState) {
              return Container(
                width: 23,
                height: 23,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreenDark,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on,
                  color: Colors.white,
                  size: 18,
                ),
              );
            },
            steps: [
              Step(
                title: Text(widget.reservation.SelectedClient?.departPlace ??
                    'Chargement...'),
                subtitle: const Text(''),
                content: const SizedBox.shrink(),
              ),
              Step(
                title: Text(widget.reservation.SelectedClient?.arrivalPlace ??
                    'Chargement...'),
                subtitle: const Text(''),
                content: const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget findingDriverWidget() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ),
      width: double.infinity,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translate('Trouver votre chauffeur...'),
            style: const TextStyle(
              fontSize: FontSizes.x2Large,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            valueColor:
                const AlwaysStoppedAnimation(AppColors.primaryGreenDark),
            backgroundColor: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(9999),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  void CancelDialog(BuildContext context, String event) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async {
            // Disable dialog close on back button press
            return false;
          },
          child: Stack(
            children: [
              // Grey overlay background
              GestureDetector(
                onTap: () {}, // Prevent taps from closing dialog
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              // Dialog content
              Center(
                child: Dialog(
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
                            'assets/images/icons/stubborn-icon-design-free-vector-Photoroom.png-Photoroom.png', // Replace with your image asset path
                            width: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            event,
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
                            "Si vous voulez un autre trajet, allez en direct et trouvez-en un.",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16.0,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16.0),
                        ElevatedButton(
                          onPressed: () async {
                            widget.reservation.currentSheet =
                                BottomSheetType.selectCar;
                            widget.reservation.reset();

                            // Navigation logic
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
                            backgroundColor: Colors.green,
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String choseTest(String index) {
    if (index == '1') {
      return "Carte bancaire";
    } else if (index == '2') {
      return 'Solde Mo Jannah';
    }
    return 'Espèces (Cash)';
  }

  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371;

    double lat1Rad = _degreesToRadians(lat1);
    double lon1Rad = _degreesToRadians(lon1);
    double lat2Rad = _degreesToRadians(lat2);
    double lon2Rad = _degreesToRadians(lon2);

    double dLat = lat2Rad - lat1Rad;
    double dLon = lon2Rad - lon1Rad;

    // Calculate distance using Haversine formula
    double a = pow(sin(dLat / 2), 2) +
        cos(lat1Rad) * cos(lat2Rad) * pow(sin(dLon / 2), 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    double distance = earthRadius * c; // Distance in kilometers
    return distance;
  }

// Helper function to convert degrees to radians
  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  Future<void> GetSolde() async {
    // Wait for 2 seconds

    // Retrieve the value from local storage
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer ${prefs.getString('token2')}";
    /* String? authToken =
        "Bearer 1886|I9KV50dyFzum8hgRFTCtBWhyXMziGRREUILFJ1BS0a422261";*/

    try {
      print("$authToken good job code");

      final response = await http.post(
        Uri.parse('$apiurl/getUserByToken'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken
        },
      );
      print(response.statusCode);
      jsonDecode(response.body).forEach((key, value) {
        print('$key: $value');
      });
      if ((response.statusCode == 200 || response.statusCode == 201)) {
        final responseData = json.decode(response.body);
        final List<dynamic>? mediaList = responseData['user']['media'];
        String imageUrl =
            "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";

        if (mediaList != null && mediaList.isNotEmpty) {
          for (final media in mediaList) {
            if (media['collection_name'] == 'photo') {
              imageUrl = media['original_url'];
              break;
            }
          }
        }

        print("imageUrl");
        print(imageUrl);
        String? token = responseData['token'];
        String? googleId2 = responseData['user']['google_id'];
        String? name = responseData['user']['username'];
        String? phone = responseData['user']['phone_number'];
        String? email = responseData['user']['email'];
        int? city = responseData['user']['city_id'];
        String? ID = responseData['user']['id'].toString();
        String? Validated = responseData['user']['valide'].toString();
        String? apitoken = responseData['user']['api_token'].toString();
        String solde = responseData['user']['account']['solde'] ?? '0';

        String enabaled = "";

        print('Token: $token');
        print('Google ID: $googleId2');
        print('Name: $name');
        print('Phone: $phone');
        print('Email: $email');
        print('City ID: $city');
        print('ID: $ID');
        print("rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr");
        print(enabaled);
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        if (responseData['user'] != null &&
            responseData['user']['vehicule_enabled'] != null &&
            responseData['user']['vehicule_enabled']['category_id'] != null) {
          String categoryId = responseData['user']['vehicule_enabled']
                  ['category_id']
              .toString();
          if (responseData['user']['vehicule_enabled']['valid'].toString() ==
              "1") {
            enabaled =
                responseData['user']['vehicule_enabled']['id'].toString();
          }
          await prefs.setString('default_car_cat', categoryId);
          print('Category ID saved successfully: $categoryId');
        } else {
          await prefs.setString('default_car_cat', "-1");
        }
        prefs.setString('profile2', imageUrl);

        prefs.setString('googleId2', googleId2 ?? '');
        prefs.setString('phone2', phone ?? '');
        prefs.setString('name2', name ?? '');
        prefs.setString('email2', email ?? '');
        prefs.setString('token2', token ?? '');
        prefs.setString('city2', city?.toString() ?? '');
        prefs.setString('user_id2', ID);
        prefs.setString('valide2', Validated);
        prefs.setString('default_car', enabaled);
        prefs.setString('apitoken2', apitoken);
        prefs.setString('solde2', solde);
      } else {
        print("salam 4 ");
      }
    } catch (error) {
      print("salam 5 $error");
    }
  }
}
