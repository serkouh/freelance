import 'dart:async';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:chauffeur/screens/trajets_screen.dart';
import 'package:chauffeur/widgets/bottom_select_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomDialog extends StatefulWidget {
  final DialogItem dialogItem;
  ReservationHandler reservation;
  final VoidCallback onDropOffSelected;
  final Function(bool value) stopandcontinue;
  BuildContext context;
  CustomDialog({
    Key? key,
    required this.dialogItem,
    required this.onDropOffSelected,
    required this.reservation,
    required this.stopandcontinue,
    required this.context,
  }) : super(key: key);

  @override
  _CustomDialogState createState() => _CustomDialogState();
}

class _CustomDialogState extends State<CustomDialog> {
  bool _isDialogShowing = false;
  OverlayEntry? _currentOverlayEntry;
  bool showDetails = true;
  int countdown = 15;
  double progress = 1.0;
  late Timer timer;
  String selectedLanguage = 'french';
  bool probleme = true;

  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    return translations[value]?[selectedLanguage] ?? value;
  }

  @override
  void initState() {
    super.initState();
    startTimer();
    _loadLanguage();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown > 0) {
        setState(() {
          countdown--;
          progress = countdown / 15;
        });
      } else {
        timer.cancel();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      //   padding: EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color.fromARGB(255, 17, 45, 72),
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.dialogItem.client.status == "en future"
                    ? const Color.fromARGB(255, 224, 135, 0)
                    : AppColors.primaryGreenDark,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Title(
                    title:
                        "${(double.parse(widget.dialogItem.client.distance) / 1000).toStringAsFixed(1)} km",
                    content: "${widget.dialogItem.client.duration} min"),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons
                          .payment, // Choose the appropriate payment method icon
                      color: Colors.white,
                      size: 20, // Adjust the size of the icon as needed
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.dialogItem.client.payment,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                buildInfoRow(
                  title: translate('Départ :'),
                  content: widget.dialogItem.client.departPlace,
                ),
                const SizedBox(height: 8),
                buildInfoRow(
                  title: translate("Arrive :"),
                  content: widget.dialogItem.client.arrivalPlace,
                ),
                if (widget.dialogItem.client.reduction != 'null')
                  const SizedBox(height: 8),
                if (widget.dialogItem.client.reduction != 'null')
                  buildInfoRow(
                    title: translate("Prix payé par le client: "),
                    content:
                        "${translate("Prix payé par le client: ")}${widget.dialogItem.client.reduction} Dh",
                  ),
                const SizedBox(height: 8),
                if (showDetails) buildDriverInfo(widget.dialogItem.client),
                if (showDetails) const SizedBox(height: 16),
                if (!showDetails) const SizedBox(height: 8),
                buildPriceSection(),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget Title({required String title, required String content}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: widget.dialogItem.client.status != "en future"
          ? MainAxisAlignment.center
          : MainAxisAlignment.spaceBetween,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              content,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (widget.dialogItem.client.status == "en future")
          Text(
            "Planifier le: ${widget.dialogItem.client.departDate.substring(5, 10)}",
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
    );
  }

  Widget buildInfoRow({required String title, required String content}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget buildPriceSection() {
    return Column(
      children: [
        if (showDetails) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                "${widget.dialogItem.client.price} Dh",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Handle "Refuser" action
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Icon(Icons.close,
                    color: Colors.white), // Refuser icon
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.popUntil(
                      context, (Route<dynamic> route) => route.isFirst);
                  showLoadingOverlay(context);
                  Future.delayed(const Duration(seconds: 10), () {
                    if (probleme) {
                      hideLoadingOverlay();
                      _showErrorDialog(context);
                    }
                  });
                  if (widget.reservation.loading == false) {
                    widget.reservation.loading = true;
                    try {
                      widget.stopandcontinue(true);
                      bool clientExists = widget.reservation.AllClient.any(
                          (client) => client.id == widget.dialogItem.client.id);
                      if (clientExists) {
                        setState(() {
                          widget.reservation.SelectedClient =
                              widget.dialogItem.client;
                        });
                        print("ooooooooooooooooooooooooooooo 0");

                        if (widget.reservation.SelectedClient!.status !=
                            "en future") {
                          Location location = Location();
                          LocationData locationData =
                              await location.getLocation();
                          print("ooooooooooooooooooooooooooooo 1");
                          LatLng userLocation = LatLng(
                            locationData.latitude!,
                            locationData.longitude!,
                          );
                          print("ooooooooooooooooooooooooooooo 2");

                          String result = await widget.reservation
                              .AcceptRide(userLocation, context);
                          print(
                              "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv");
                          if (result == '') {
                            print("ooooooooooooooooooooooooooooo 3");
                            probleme = false;
                            hideLoadingOverlay();
                            widget.onDropOffSelected();

                            print("ooooooooooooooooooooooooooooo 4");

                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();

                            const storage = FlutterSecureStorage();

                            String defaultMap =
                                await storage.read(key: 'default_map') ??
                                    'Majanah Map';

                            if (defaultMap == 'waze') {
                              widget.reservation.mapshown = true;
                              launchWaze();
                            }

                            print("ooooooooooooooooooooooooooooo 5");
                          } else {
                            probleme = false;
                            hideLoadingOverlay();
                            widget.stopandcontinue(false);

                            widget.reservation.SelectedClient = null;
                            Fluttertoast.showToast(
                              msg: result,
                              toastLength: Toast.LENGTH_LONG,
                              gravity: ToastGravity.BOTTOM,
                              timeInSecForIosWeb: 3,
                              backgroundColor:
                                  Colors.red, // Setting background color to red
                              textColor:
                                  Colors.white, // Setting text color to white
                            );
                          }
                        } else {
                          Location location = Location();
                          LocationData locationData =
                              await location.getLocation();

                          LatLng userLocation = LatLng(
                            locationData.latitude!,
                            locationData.longitude!,
                          );
                          widget.reservation.instant = false;
                          String result = await widget.reservation
                              .AcceptRide(userLocation, context);
                          print(
                              "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv");
                          if (result == '') {
                            probleme = false;
                            hideLoadingOverlay();
                            widget.reservation.SelectedClient = null;
                            _showCongratulatoryDialog(widget.context);
                          } else {
                            probleme = false;
                            hideLoadingOverlay();
                            widget.reservation.SelectedClient = null;
                            Fluttertoast.showToast(
                              msg: result,
                              toastLength: Toast.LENGTH_LONG,
                              gravity: ToastGravity.BOTTOM,
                              timeInSecForIosWeb: 3,
                              backgroundColor:
                                  Colors.red, // Setting background color to red
                              textColor:
                                  Colors.white, // Setting text color to white
                            );
                          }
                          widget.reservation.SelectedClient = null;
                        }
                      } else {
                        probleme = false;
                        hideLoadingOverlay();
                        widget.stopandcontinue(false);
                        widget.reservation.SelectedClient = null;
                        final snackBar = SnackBar(
                          /// need to set following properties for best effect of awesome_snackbar_content
                          elevation: 0,
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: Colors.transparent,
                          content: AwesomeSnackbarContent(
                            title: 'Error',
                            message: 'Reservation deja prise',

                            /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
                            contentType: ContentType.failure,
                          ),
                        );

                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(snackBar);
                      }
                      widget.reservation.loading = false;
                    } catch (e) {
                      probleme = false;
                      hideLoadingOverlay();
                      Fluttertoast.showToast(
                        msg: e.toString(),
                        toastLength: Toast.LENGTH_LONG,
                        gravity: ToastGravity.BOTTOM,
                        timeInSecForIosWeb: 3,
                        backgroundColor:
                            Colors.red, // Setting background color to red
                        textColor: Colors.white, // Setting text color to white
                      );
                      widget.reservation.loading = false;
                    }
                  } else {
                    probleme = false;
                    hideLoadingOverlay();
                    Fluttertoast.showToast(
                      msg: "L'acceptation est en cours",
                      toastLength: Toast.LENGTH_LONG,
                      gravity: ToastGravity.BOTTOM,
                      timeInSecForIosWeb: 3,
                      backgroundColor:
                          Colors.red, // Setting background color to red
                      textColor: Colors.white, // Setting text color to white
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreenDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Icon(Icons.check,
                    color: Colors.white), // Accepter icon
              ),
            ],
          ),
        ],
        if (!showDetails)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                "${widget.dialogItem.client.price} Dh",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    showDetails = !showDetails;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      widget.dialogItem.client.status == "en future"
                          ? const Color.fromARGB(255, 224, 135, 0)
                          : AppColors.primaryGreenDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(
                        color: Colors.white, width: 2), // White border
                  ),
                ),
                child: showDetails
                    ? const Icon(Icons.arrow_upward,
                        color: Colors.white) // Show close icon
                    : Text(
                        translate('Voir détails'),
                        style: const TextStyle(color: Colors.white),
                      ), // Show "Voir détails" text
              ),
            ],
          ),
      ],
    );
  }

  void hideLoadingOverlay() {
    _currentOverlayEntry?.remove();
    _currentOverlayEntry = null;
    _isDialogShowing = false;
  }

  Widget buildDriverInfo(Trip driver) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 25,
                foregroundColor: Colors.white,
                backgroundColor: Colors.white,
                backgroundImage: NetworkImage(driver.image),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                driver.username,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person, color: Colors.grey[100]),
                  const SizedBox(width: 4),
                  Text(
                    "${driver.NuberPeople} ${translate("personnes")}",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey[100],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone, color: Colors.grey[100]),
                  const SizedBox(width: 4),
                  Text(
                    driver.phone,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey[100],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  _showCongratulatoryDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
            onWillPop: () async {
              // Disable dialog close on back button press
              return false;
            },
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
                    const SizedBox(height: 20),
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
                        translate('Future trajet!'),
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
                        translate('Traject future bien planifier'),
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
                        widget.reservation.SelectedClient = null;
                        widget.reservation.loading = false;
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
            ));
      },
    );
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

  String choseTest(String index) {
    if (index == '1') {
      return "Carte bancaire";
    } else if (index == '2') {
      return 'Solde Mo Jannah';
    }
    return 'Espèces (Cash)';
  }

  void showLoadingOverlay(BuildContext context) {
    if (_isDialogShowing) return; // Prevent showing multiple overlays
    _isDialogShowing = true;

    OverlayState overlayState = Overlay.of(context);
    OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // ModalBarrier to block interactions with underlying widgets
          ModalBarrier(
            dismissible: false,
            color: Colors.black.withOpacity(0.5),
          ),
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.primaryGreenDark),
                ),
                SizedBox(height: 20),
                /*   Text(
                  'Loading...',
                  style: TextStyle(
                    color: AppColors.primaryGreenDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),*/
              ],
            ),
          ),
        ],
      ),
    );

    overlayState.insert(overlayEntry);

    // Store the overlay entry to hide it later
    _currentOverlayEntry = overlayEntry;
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
