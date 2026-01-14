import 'dart:math';

import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:chauffeur/screens/home_screen.dart';
import 'package:chauffeur/widgets/bottom_select_sheet.dart';
import 'package:flutter/material.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DrawerToggle extends StatefulWidget {
  final String title;
  ReservationHandler reservation;

  DrawerToggle({
    Key? key,
    required this.title,
    required this.reservation,
  }) : super(key: key);

  @override
  _DrawerToggleState createState() => _DrawerToggleState();
}

class _DrawerToggleState extends State<DrawerToggle> {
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

    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      left: 16,
      child: Builder(
        builder: (BuildContext context) {
          return SizedBox(
            height: 200,
            child: Column(children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.primaryGreenDark,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: IconButton(
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  icon: const Icon(
                    Icons.menu,
                    color: Colors.white,
                    size: 24.0,
                  ),
                ),
              ),
              if (widget.reservation.islive)
                const SizedBox(
                  height: 20,
                ),
              if (widget.reservation.islive)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red.shade900,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: IconButton(
                    onPressed: () {
                      FermerResevation(context);
                    },
                    icon: const Icon(
                      Icons.wifi_off,
                      color: Colors.white,
                      size: 24.0,
                    ),
                  ),
                ),
              if (widget.reservation.SelectedClient != null)
                const SizedBox(
                  height: 20,
                ),
              if (widget.reservation.SelectedClient != null)
                Container(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 239, 246, 255),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: InkWell(
                    onTap: () {
                      launchWaze();
                    },
                    child: Padding(
                      padding:
                          const EdgeInsets.all(8.0), // Adjust padding as needed
                      child: Image.asset(
                        'assets/images/icons/waze.png', // Replace with your image path
                        width: 30.0,
                        height: 30.0,
                      ),
                    ),
                  ),
                ),
            ]),
          );
        },
      ),
    );
  }

  double generateRandomLatitude() {
    // Latitude range for Tangier: 35.7008° N to 35.7863° N
    return 35.7008 + Random().nextDouble() * (35.7863 - 35.7008);
  }

// Function to generate a random longitude within the bounds of Tangier
  double generateRandomLongitude() {
    // Longitude range for Tangier: 5.8998° W to 5.7897° W
    return -5.8998 + Random().nextDouble() * (-5.7897 + 5.8998);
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

  FermerResevation(BuildContext context) {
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
                    'assets/images/icons/wdas.png', // Replace with your image asset path
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    translate("Vous voulez être déconnecté"),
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
                    translate("Confirmer d'être déconnecté par défaut"),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 32.0),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text(
                            translate('Annuler'),
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          const storage = FlutterSecureStorage();
                          await storage.write(key: 'golive2', value: '2');
                          widget.reservation.currentSheet =
                              BottomSheetType.selectCar;
                          widget.reservation.islive = false;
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
                      )
                    ]),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        );
      },
    );
  }
}
