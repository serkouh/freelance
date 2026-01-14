import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/screens/trajets_screen.dart';
import 'package:chauffeur/widgets/bottom_select_sheet.dart';
import 'package:flutter/material.dart';
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/font_sizes.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class ConfirmLocationBox extends StatefulWidget {
  const ConfirmLocationBox({
    Key? key,
    required this.onDropOffSelected,
    required this.openSearchBox,
    required this.reservation,
  }) : super(key: key);

  final VoidCallback onDropOffSelected;
  final VoidCallback openSearchBox;
  final ReservationHandler reservation;

  @override
  _ConfirmLocationBoxState createState() => _ConfirmLocationBoxState();
}

class _ConfirmLocationBoxState extends State<ConfirmLocationBox> {
  String selectedLanguage = 'french';
  List<Trip> OldClient = [];
  OverlayEntry? _currentOverlayEntry;

  Future<void> _loadLanguage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = prefs.getString('selectedLanguage') ?? 'french';
    });
  }

  bool probleme = true;

  String translate(String value) {
    Map<String, dynamic> translations =
        Translations.translations['translations'][0];
    print(selectedLanguage);
    return translations[value]?[selectedLanguage] ?? value;
  }

  final int _selectedSeats = 5;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translate('Select a client'),
            style: TextStyle(
              fontSize: FontSizes.x3Large,
              fontWeight: FontWeight.w900,
              color: Colors.grey.shade900,
            ),
          ),
          const SizedBox(height: 10),
          // this is the search bar
          GestureDetector(
            onTap: () {
              widget.openSearchBox();
            },
            child: Row(
              children: [
                // this is the search icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 28,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
                const SizedBox(width: 10),
                widget.reservation.AllClient.isEmpty
                    ? SizedBox(
                        height: 60,
                        width: MediaQuery.of(context).size.width * 0.8,
                        child: findingDriverWidget())
                    : widget.reservation.SelectedClient == null
                        ? Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${widget.reservation.AllClient.length} ${translate('Clients près de vous en ce moment')}",
                                  style: TextStyle(
                                    fontSize: FontSizes.large,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade900,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  translate(
                                      "Faites glisser vers le haut pour voir tous les clients."),
                                  style: TextStyle(
                                    fontSize: FontSizes.medium,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey.shade600,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          )
                        : Expanded(
                            child: Row(
                            children: [
                              Expanded(
                                  child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    translate("Client choisi ") +
                                        widget.reservation.SelectedClient!
                                            .username,
                                    style: TextStyle(
                                      fontSize: FontSizes.large,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade900,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    widget.reservation.SelectedClient!
                                        .departPlace,
                                    style: TextStyle(
                                      fontSize: FontSizes.medium,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey.shade600,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              )),
                              ElevatedButton(
                                onPressed: () async {
                                  showLoadingOverlay(context);
                                  Future.delayed(const Duration(seconds: 10),
                                      () {
                                    if (probleme) {
                                      hideLoadingOverlay();
                                      _showErrorDialog(context);
                                    }
                                  });
                                  if (widget.reservation.loading == false) {
                                    widget.reservation.loading = true;
                                    try {
                                      bool clientExists = widget
                                          .reservation.AllClient
                                          .any((client) =>
                                              client.id ==
                                              widget.reservation.SelectedClient!
                                                  .id
                                                  .toString());
                                      if (clientExists) {
                                        if (widget.reservation.SelectedClient!
                                                .status !=
                                            "en future") {
                                          Location location = Location();
                                          LocationData locationData =
                                              await location.getLocation();

                                          LatLng userLocation = LatLng(
                                            locationData.latitude!,
                                            locationData.longitude!,
                                          );
                                          String result = await widget
                                              .reservation
                                              .AcceptRide(
                                                  userLocation, context);
                                          print(
                                              "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv$result");
                                          if (result == '') {
                                            probleme = false;

                                            hideLoadingOverlay();

                                            widget.onDropOffSelected();

                                            const storage =
                                                FlutterSecureStorage();

                                            String defaultMap = await storage
                                                    .read(key: 'default_map') ??
                                                'Majanah Map';
                                            if (defaultMap == 'waze') {
                                              widget.reservation.mapshown =
                                                  true;

                                              launchWaze();
                                            }
                                          } else {
                                            probleme = false;

                                            hideLoadingOverlay();

                                            widget.reservation.SelectedClient =
                                                null;
                                            Fluttertoast.showToast(
                                              msg: result,
                                              toastLength: Toast.LENGTH_LONG,
                                              gravity: ToastGravity.BOTTOM,
                                              timeInSecForIosWeb: 3,
                                              backgroundColor: Colors
                                                  .red, // Setting background color to red
                                              textColor: Colors
                                                  .white, // Setting text color to white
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
                                          String result = await widget
                                              .reservation
                                              .AcceptRide(
                                                  userLocation, context);
                                          print(
                                              "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv$result");
                                          if (result == '') {
                                            probleme = false;

                                            hideLoadingOverlay();

                                            _showCongratulatoryDialog(context);
                                          } else {
                                            probleme = false;

                                            hideLoadingOverlay();

                                            Fluttertoast.showToast(
                                              msg: result,
                                              toastLength: Toast.LENGTH_LONG,
                                              gravity: ToastGravity.BOTTOM,
                                              timeInSecForIosWeb: 3,
                                              backgroundColor: Colors.red,
                                              textColor: Colors.white,
                                            );
                                          }
                                          widget.reservation.SelectedClient =
                                              null;
                                        }
                                      } else {
                                        probleme = false;

                                        hideLoadingOverlay();

                                        widget.reservation.SelectedClient =
                                            null;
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
                                        backgroundColor: Colors
                                            .red, // Setting background color to red
                                        textColor: Colors
                                            .white, // Setting text color to white
                                      );
                                      widget.reservation.loading = false;
                                    }
                                    widget.reservation.loading = false;
                                  } else {
                                    probleme = false;

                                    hideLoadingOverlay();

                                    Fluttertoast.showToast(
                                      msg: "L'acceptation est en cours",
                                      toastLength: Toast.LENGTH_LONG,
                                      gravity: ToastGravity.BOTTOM,
                                      timeInSecForIosWeb: 3,
                                      backgroundColor: Colors
                                          .red, // Setting background color to red
                                      textColor: Colors
                                          .white, // Setting text color to white
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  backgroundColor: widget.reservation
                                              .SelectedClient!.status ==
                                          "en future"
                                      ? const Color.fromARGB(255, 224, 135, 0)
                                      : const Color(0xFF0E7255),
                                  fixedSize: const Size(40, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        10.0), // Adjust the borderRadius as per your preference
                                  ),
                                ),
                                child: const Icon(
                                  Icons.check,
                                  size:
                                      25.0, // Adjust the icon size as per your preference
                                  color: Colors
                                      .white, // Adjust the icon color as per your preference
                                ),
                              )
                            ],
                          )),
              ],
            ),
          ),
          const SizedBox(height: 20),
          widget.reservation.AllClient.isEmpty
              ? const SizedBox()
              : SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      print('Confirm Location');
                      widget.openSearchBox();
                    },
                    style: BtnStyles.primaryBtn(),
                    child: Text(translate('Voir tous les clients')),
                  ),
                ),
        ],
      ),
    );
  }

  void hideLoadingOverlay() {
    _currentOverlayEntry?.remove();
    _currentOverlayEntry = null;
  }

  void showLoadingOverlay(BuildContext context) {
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
                /* Text(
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
            translate('Trouver des clients'),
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
                    widget.reservation.currentSheet = BottomSheetType.selectCar;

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
/*Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reservation.AllClient.length.toString() +
                                  ' Client near you right now',
                              style: TextStyle(
                                fontSize: FontSizes.large,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade900,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "drag the dialog up to see all clients",
                              style: TextStyle(
                                fontSize: FontSizes.medium,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey.shade600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      )
                    : */