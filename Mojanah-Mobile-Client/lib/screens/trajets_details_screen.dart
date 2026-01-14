import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/backend/handlers/reservations.dart';
import 'package:mojanah/screens/ContinueTrject.dart';
import 'package:mojanah/screens/ThreeStepDialog.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/utils/constants/variables.dart';
import 'package:mojanah/widgets/c_divider.dart';
import 'package:mojanah/widgets/drag_handle.dart';
import 'package:mojanah/widgets/pop_app_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TrajetsDetailsScreen extends StatefulWidget {
  final Reservation reservation;

  const TrajetsDetailsScreen({Key? key, required this.reservation}) : super(key: key);

  @override
  _TrajetsDetailsScreenState createState() => _TrajetsDetailsScreenState();
}

class _TrajetsDetailsScreenState extends State<TrajetsDetailsScreen> {
  late String _mapStyleString;
  List<LatLng> polylineCoordinates = [];

  void getPolyPoints() async {
    PolylinePoints polylinePoints = PolylinePoints();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      distanceApiKey,
      PointLatLng(
        widget.reservation.getPoints()[0].latitude,
        widget.reservation.getPoints()[0].longitude,
      ),
      PointLatLng(
        widget.reservation.getPoints()[1].latitude,
        widget.reservation.getPoints()[1].longitude,
      ),
    );

    if (result.points.isNotEmpty) {
      polylineCoordinates = [];
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
      _controller.future.then((value) {
        value.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(
              widget.reservation.getPoints()[1].latitude,
              widget.reservation.getPoints()[1].longitude,
            ),
            14,
          ),
        );
      });
    } else {}
    setState(() {});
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
    super.initState();
    _loadLanguage();
    print(widget.reservation.id.toString());
    getPolyPoints();
    rootBundle.loadString('assets/data/map_styles.json').then((string) {
      _mapStyleString = string;
    });
  }

  final Completer<GoogleMapController> _controller = Completer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PopAppBar(title: "", color: Colors.white),
      backgroundColor: Colors.white,
      body: Container(
        color: Colors.grey.shade100,
        child: SingleChildScrollView(
          child: Column(
            children: [
              trajectsDetailsSection(context),
              const SizedBox(
                height: 12,
              ),
              trajectSummarySection(),
              const SizedBox(
                height: 12,
              ),
              DetailsSection(),
              const SizedBox(
                height: 12,
              ),
              if (widget.reservation.Annulation != '')
                TrajectAnnuler(widget.reservation.Annulation),
              const SizedBox(
                height: 12,
              ),
              RelamerCeTraject(),
              const SizedBox(
                height: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget trajectSummarySection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            translate('Paiement'),
            style: const TextStyle(
              fontSize: FontSizes.xLarge,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Text(
                translate('Frais'),
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.green,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.reservation.price} MAD',
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          if (widget.reservation.SubPrice != '0')
            const SizedBox(
              height: 5,
            ),
          if (widget.reservation.SubPrice != '0')
            Row(
              children: [
                Text(
                  translate('Promotion'),
                  style: const TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.green,
                  ),
                ),
                const Spacer(),
                Text(
                  '${(widget.reservation.price - double.parse(widget.reservation.SubPrice)).toStringAsFixed(2)} MAD',
                  style: const TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          const Divider(
            thickness: 1,
            height: 32,
          ),
          // total
          Row(
            children: [
              Text(
                translate('Total'),
                style: const TextStyle(
                  fontSize: FontSizes.large,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${double.parse(widget.reservation.SubPrice == '0' ? widget.reservation.price.toString() : widget.reservation.SubPrice).toStringAsFixed(2)} MAD',
                style: const TextStyle(
                  fontSize: FontSizes.large,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget DetailsSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            translate('Details'),
            style: const TextStyle(
              fontSize: FontSizes.xLarge,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(Icons.access_time,
                  color: AppColors.primaryGreenDark), // Icon for 'Duree'
              const SizedBox(width: 5), // Add some space between the icon and text
              Text(
                translate('Durée'),
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.reservation.duration} min',
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.directions_walk,
                  color: AppColors.primaryGreenDark), // Icon for 'distance'
              const SizedBox(width: 5),
              Text(
                translate('distance'),
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
              const Spacer(),
              Text(
                '${((widget.reservation.distance) / 1000).toStringAsFixed(2)} km',
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.people, color: AppColors.primaryGreenDark),
              const SizedBox(width: 5),
              Text(
                translate('Nombre de personne'),
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
              const Spacer(),
              Text(
                widget.reservation.passengers.toString(),
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.payment,
                  color: AppColors
                      .primaryGreenDark), // Icon for 'Mode de paiement'
              const SizedBox(width: 5),
              Text(
                translate('Mode de paiement'),
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
              const Spacer(),
              Text(
                choseTest(widget.reservation.payement),
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          if (widget.reservation.selected_car != null)
            Row(
              children: [
                const Icon(Icons.directions_car,
                    color: AppColors
                        .primaryGreenDark), // Icon for 'Veecule categories'
                const SizedBox(width: 5),
                Text(
                  translate('Véhicule catégories'),
                  style: const TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.black,
                  ),
                ),
                const Spacer(),
                Text(
                  widget.reservation.selected_car?.label ?? '',
                  style: const TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget TrajectAnnuler(String datajson) {
    Map<String, dynamic> data = jsonDecode(datajson.replaceAll("'", "\""));

    String message = data['msg'];
    String role = data['role'] == "Client"
        ? translate("vous")
        : translate("votre chauffeur");

    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          color: Colors.white,
        ),
        child: Directionality(
          textDirection: selectedLanguage == 'arabic'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                translate('Reservation annuler par') + " " + role + ' !',
                style: TextStyle(
                    fontSize: FontSizes.xLarge,
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade900),
              ),
              const SizedBox(
                height: 12,
              ),
              Text(
                translate("Cause d'annulation: ") + translate(message),
                style: const TextStyle(
                  fontSize: FontSizes.medium,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ));
  }

  Widget trajectsDetailsSection(BuildContext context) {
    DateTime departureDate =
        DateTime.parse(widget.reservation.departDate.substring(0, 10));
    DateTime currentDate = DateTime.now();
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        color: Colors.white,
      ),
      child: Column(
        children: <Widget>[
          GestureDetector(
            onTap: () {
              // show modal
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return driverDetailsSheet(context);
                },
              );
            },
            child: trajetWithHeader(),
          ),
          trajetMap(),
          trajetDetails(),
          widget.reservation.status == "en cours" ||
                  (widget.reservation.status == "en attendant" &&
                      (widget.reservation.departDate.substring(0, 10) ==
                              DateTime.now().toString().substring(0, 10) ||
                          departureDate.isBefore(currentDate)))
              ? ContinueTraject()
              : obtenirAide(),
        ],
      ),
    );
  }

  Widget driverDetailsSheet(BuildContext context) {
    return Wrap(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              const DragHandle(),
              // Close button icon
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close),
                    style: BtnStyles.iconBtn(paddingX: 5, paddingY: 5),
                  ),
                ],
              ),
              // driver details
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundImage: AssetImage('assets/images/no-profile.png'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.reservation.vehiculeId,
                    style: const TextStyle(
                      fontSize: FontSizes.xLarge,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    translate('Membre depuis ') + widget.reservation.joined,
                    style: const TextStyle(
                      fontSize: FontSizes.medium,
                      color: Colors.black54,
                    ),
                  ),
                  const CDivider(
                    marginY: 16,
                    paddingX: 0,
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      translate('Marticule'),
                      style: TextStyle(
                        fontSize: FontSizes.medium,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      widget.reservation.matricule,
                      style: const TextStyle(
                        fontSize: FontSizes.large,
                        color: Colors.black87,
                      ),
                    ),
                    const CDivider(
                      marginY: 16,
                      paddingX: 0,
                    ),
                    Text(
                      translate('Véhicule'),
                      style: TextStyle(
                        fontSize: FontSizes.medium,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      widget.reservation.vehiculeId,
                      style: const TextStyle(
                        fontSize: FontSizes.large,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget obtenirAide() {
    DateTime departureDate =
        DateTime.parse(widget.reservation.departDate.substring(0, 10));
    DateTime currentDate = DateTime.now();

    int differenceInDays =
        departureDate.difference(currentDate).inDays.abs() + 1;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            onPressed: () {},
            style: BtnStyles.ghostBtn(),
            child: Text(widget.reservation.status == "en attendant"
                ? ("${translate("traject commande dans ")}$differenceInDays j")
                : translate('Obtenir de l\'aide sur un trajet')),
          ),
          const SizedBox(height: 8),
          Text(
            translate(
                'Des questions sur le trajet? Contactez le conducteur pour obtenir de l\'aide.'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: FontSizes.small,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget RelamerCeTraject() {
    DateTime departureDate =
        DateTime.parse(widget.reservation.departDate.substring(0, 10));
    DateTime currentDate = DateTime.now();

    int differenceInDays =
        departureDate.difference(currentDate).inDays.abs() + 1;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return ThreeStepDialog(widget.reservation.referenceNumber);
            },
          );
        },
        style: BtnStyles.primaryBtn(),
        child: Text(translate('Réclamer ce trajet')),
      ),
    );
  }

  Widget ContinueTraject() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ContinueTrajectScreen(
                      reservation: widget.reservation.toReservationHandler()),
                ),
              );
            },
            style: BtnStyles.primaryBtn(),
            child: Text(translate('Continuer le traject')),
          ),
          const SizedBox(height: 8),
          Text(
            translate(
                "J'espère que vous appréciez le trajet, assurez-vous d'être à l'heure."),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: FontSizes.small,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget trajetDetails() {
    // steps
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(
        height: 20,
      ),
      Padding(
        padding: const EdgeInsets.only(left: 50.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.reservation.referenceNumber,
                style: const TextStyle(
                  fontSize: FontSizes.large,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: () {
                Clipboard.setData(
                    ClipboardData(text: widget.reservation.referenceNumber));
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(translate('Copied to clipboard'))));
              },
            ),
          ],
        ),
      ),
      Stepper(
        connectorThickness: 2,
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
            decoration: BoxDecoration(
              color:
                  stepIndex == 0 ? AppColors.primaryGreenDark : Colors.blueGrey,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        },
        steps: [
          Step(
            title: Text(widget.reservation.departPlace),
            subtitle:
                Text(translate('Départ à ') + widget.reservation.departDate),
            content: const SizedBox.shrink(),
          ),
          Step(
            title: Text(widget.reservation.arrivalPlace),
            subtitle:
                Text(translate('Arrivée ') + widget.reservation.departDate),
            content: const SizedBox.shrink(),
          ),
        ],
      )
    ]);
  }

  Widget trajetMap() {
    return Container(
      height: 170,
      color: Colors.grey.shade200,
      child: GoogleMap(
        myLocationEnabled: true,
        minMaxZoomPreference: const MinMaxZoomPreference(0, 17),
        zoomControlsEnabled: false,
        initialCameraPosition: const CameraPosition(
          target: LatLng(35.76727, -5.79975),
          zoom: 8.0,
        ),
        compassEnabled: false,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
          _controller.future.then((value) {
            value.setMapStyle(_mapStyleString);
          });
        },
        polylines: {
          Polyline(
            polylineId: PolylineId(translate('route')),
            color: AppColors.primaryGreenDark.withOpacity(0.7),
            points: polylineCoordinates,
            width: 4,
            endCap: Cap.roundCap,
            startCap: Cap.roundCap,
          )
        },
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          Factory<OneSequenceGestureRecognizer>(
            () => EagerGestureRecognizer(),
          ),
        },
      ),
    );
  }

  Widget trajetWithHeader() {
    return Directionality(
      textDirection:
          selectedLanguage == 'arabic' ? TextDirection.ltr : TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        height: 70,
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: NetworkImage(widget.reservation.chauffeur.Image),
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    widget.reservation.chauffeurId != "Reservation Non accepter"
                        ? translate('Trajet avec ') +
                            widget.reservation.chauffeurId
                        : "Reservation Non accepter",
                    style: const TextStyle(
                      fontSize: FontSizes.xLarge,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  widget.reservation.departDate,
                  style: const TextStyle(
                    fontSize: FontSizes.medium,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _moveCameraToFitPolyline() async {
    final GoogleMapController controller = await _controller.future;
    print("moving");
    List<LatLng> points = widget.reservation.getPoints();

    if (points.isNotEmpty) {
      LatLngBounds bounds = _boundsFromLatLngList(points);

      controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 0));
    } else {
      print("No points found");
    }
  }

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;

    for (LatLng latLng in list) {
      if (x0 == null || latLng.latitude < x0) x0 = latLng.latitude;
      if (x1 == null || latLng.latitude > x1) x1 = latLng.latitude;
      if (y0 == null || latLng.longitude < y0) y0 = latLng.longitude;
      if (y1 == null || latLng.longitude > y1) y1 = latLng.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(x0!, y0!),
      northeast: LatLng(x1!, y1!),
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
}


//https://www.google.com/search?q=flutter&oq=flutter&gs_lcrp=EgZjaHJvbWUqDggAEEUYJxg7GIAEGIoFMg4IABBFGCcYOxiABBiKBTIOCAEQRRgnGDsYgAQYigUyDAgCEAAYQxiABBiKBTIMCAMQABhDGIAEGIoFMgwIBBAAGEMYgAQYigUyDAgFEAAYQxiABBiKBTIMCAYQABhDGIAEGIoFMgwIBxAAGEMYgAQYigUyDAgIEAAYQxiABBiKBTIMCAkQABhDGIAEGIoF0gEHODU0ajBqN6gCCLACAQ&sourceid=chrome&ie=UTF-8
//https://www.google.com/search?q=flutter&sca_esv=4ce04de13f7e18f6&sca_upv=1&sxsrf=ADLYWILv6Rte5cReZOrvWQ1jD0iLcI7VJA:1717768386979&source=lnt&tbs=qdr:w&sa=X&sqi=2&ved=2ahUKEwjhnIz00cmGAxXvQvEDHSPlKwQQpwV6BAgCEAk&biw=1707&bih=932&dpr=1.5