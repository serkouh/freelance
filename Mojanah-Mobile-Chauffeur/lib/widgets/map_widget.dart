import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:chauffeur/backend/handlers/ProfileHandler.dart';
import 'package:chauffeur/backend/handlers/TranslationFile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:location/location.dart' as loc;
import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/theme/app_colors.dart';
import 'package:chauffeur/utils/constants/sizes.dart';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'dart:ui' as ui;
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:permission_handler/permission_handler.dart' as per;
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class MapWidget extends StatefulWidget {
  MapWidget({
    super.key,
    required this.onchaged,
    required this.screenHeight,
    required this.userIsOnSelectCarSheet,
    required this.reservation,
  });

  final double screenHeight;
  final bool userIsOnSelectCarSheet;
  ReservationHandler reservation;
  final Function(double latitude, double longitude) onchaged;

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  String timing = '0';
  Set<Marker> markers = {};
  String? _mapStyleString;
  final Completer<GoogleMapController> _controller = Completer();
  LatLng _mapChosenLocation = const LatLng(35.76727, -5.79975);
  ValueNotifier<bool> mapBeingDragged = ValueNotifier(false);
  LatLng _sourceLocation = const LatLng(35.763811, -5.800622);
  LatLng _destinationLocation = const LatLng(35.760179, -5.804713);
  List<LatLng> polylineCoordinates = [];
  List<LatLng> polylineCoordinate2 = [];
  BitmapDescriptor markerIcon = BitmapDescriptor.defaultMarker;
  BitmapDescriptor caricon = BitmapDescriptor.defaultMarker;
  BitmapDescriptor whitecar = BitmapDescriptor.defaultMarker;

  BitmapDescriptor texiIcon = BitmapDescriptor.defaultMarker;
  BitmapDescriptor PinIcon = BitmapDescriptor.defaultMarker;
  LatLng UserLocation = const LatLng(35.760179, -5.804713);
  List<Map<String, LatLng>> latLngList = [];
  Marker? midlleMark;
  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }

  _getMarkerIcon() async {
    final Uint8List markerIconz =
        await getBytesFromAsset('assets/images/icons/circle-marker-38.png', 50);

    markerIcon = await BitmapDescriptor.fromBytes(
      markerIconz,
    );
  }

  _getPinIcon() async {
    final Uint8List markerIconz =
        await getBytesFromAsset('assets/images/icons/pin.png', 130);
    PinIcon = await BitmapDescriptor.fromBytes(markerIconz);
  }

  TaxiComingIcon() async {
    final Uint8List markerIconz = await getBytesFromAsset(
        'assets/images/icons/top-view-sports-car-.png', 130);
    texiIcon = await BitmapDescriptor.fromBytes(markerIconz);
  }

  _getMarkerIconCars() async {
    Uint8List markerIconz =
        await getBytesFromAsset('assets/images/icons/744ff465.png', 130);
    caricon = await BitmapDescriptor.fromBytes(markerIconz);
    markerIconz =
        await getBytesFromAsset('assets/images/icons/car (1).png', 130);
    whitecar = await BitmapDescriptor.fromBytes(markerIconz);
    List<Map<String, LatLng>> temp =
        await widget.reservation.fetchallCloseCars();
    setState(() {
      latLngList = temp;
    });
  }

  String banana = '';

  void getCurrentLocatsion() async {
    loc.Location location = loc.Location();
    loc.LocationData locationData = await location.getLocation();
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
          locationData.latitude!, locationData.longitude!);

      if (placemarks.isNotEmpty && banana == '') {
        banana = '1';
        String? cityName = placemarks[0].locality;
        print('City Name: $cityName');
        if (cityName.toString() == "null" ||
            (cityName.toString().toLowerCase() != "tanger" &&
                cityName.toString().toLowerCase() != "طنجة" &&
                cityName.toString().toLowerCase() != "tangier")) {
          /* if (widget.reservation.SelectedClient == null) {
            Unavailaale(context);
          }*/
        } else {
          ProfileHandler().updateville("1");
        }
      }
      if (widget.reservation.step == 0) {
        _controller.future.then((value) {
          value.animateCamera(
            CameraUpdate.newLatLng(
              LatLng(
                locationData.latitude!,
                locationData.longitude!,
              ),
            ),
          );
        });
      }
      UserLocation = LatLng(
        locationData.latitude!,
        locationData.longitude!,
      );
      Marker sourceMarker = Marker(
        markerId: const MarkerId('source2'),
        position: LatLng(
          locationData.latitude!,
          locationData.longitude!,
        ),
        icon: texiIcon,
      );
      setState(() {
        currentuser = sourceMarker;
      });
      ProfileHandler().updategeolocation(
          UserLocation.latitude.toString(), UserLocation.longitude.toString());
      Timer(const Duration(seconds: 5), () {
        getPolyPointsDistance();
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  void getPolyPoints() async {
    if (widget.reservation.SelectedClient == null) {
      setState(() {
        //  dynamicMarkers = [];
        polylineCoordinates = [];
      });
      return;
    }

    addStaticMarkers();
    if (polylineCoordinates.length < 10) {
      do {
        PolylinePoints polylinePoints = PolylinePoints();

        PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
          distanceApiKey,
          PointLatLng(widget.reservation.SelectedClient!.departlat,
              widget.reservation.SelectedClient!.departlong),
          PointLatLng(widget.reservation.SelectedClient!.arrivlat,
              widget.reservation.SelectedClient!.arrivelong),
        );
        if (result.points.isNotEmpty) {
          polylineCoordinates = [];
          for (var point in result.points) {
            polylineCoordinates.add(LatLng(point.latitude, point.longitude));
          }
          addStaticMarkers();
          _controller.future.then((value) {
            value.animateCamera(
              CameraUpdate.newLatLngZoom(
                LatLng(widget.reservation.SelectedClient!.departlat,
                    widget.reservation.SelectedClient!.departlong),
                14,
              ),
            );
          });
          if (polylineCoordinates.length > 5 &&
              widget.reservation.SelectedClient != null) {
            midlleMark = await TextMarker(
              position: polylineCoordinates[
                  int.parse((polylineCoordinates.length ~/ 2).toString())],
              text: "${widget.reservation.SelectedClient!.duration} min",
            ).toMarker();
          }
        } else {}

        setState(() {});
      } while (polylineCoordinates.length < 10);
    } else if (widget.reservation.SelectedClient == null) {
      polylineCoordinates = [];
    }
  }

  void getPolyPointsDistance() async {
    setState(() {});
    if (widget.reservation.SelectedClient == null) {
      setState(() {
        polylineCoordinate2 = [];
      });
      return;
    }
    PolylinePoints polylinePoints = PolylinePoints();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      distanceApiKey,
      PointLatLng(
          currentuser!.position.latitude, currentuser!.position.longitude),
      PointLatLng(widget.reservation.SelectedClient!.departlat,
          widget.reservation.SelectedClient!.departlong),
    );
    if (result.points.isNotEmpty) {
      polylineCoordinate2 = [];
      for (var point in result.points) {
        polylineCoordinate2.add(LatLng(point.latitude, point.longitude));
      }
    }

    setState(() {});
  }

  void setDropOffLocation() {
    setState(() {
      _destinationLocation = _mapChosenLocation;
    });
  }

  void setPickUpLocation() {
    setState(() {
      _sourceLocation = _mapChosenLocation;
    });
  }

  double getRandomDouble(double min, double max) {
    final Random random = Random();
    return min + random.nextDouble() * (max - min);
  }

  LatLng getRandomLatLngInTangier() {
    const double minLat = 35.7201;
    const double maxLat = 35.8020;
    const double minLng = -5.8794;
    const double maxLng = -5.7477;

    final double randomLat = getRandomDouble(minLat, maxLat);
    final double randomLng = getRandomDouble(minLng, maxLng);

    return LatLng(randomLat, randomLng);
  }

  Marker? currentuser;
  List<Marker> staticMarkers = [];
  List<Marker> dynamicMarkers = [];

  void startAddingMarkers() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      addDynamicMarkers();
    });
    _timer2 = Timer.periodic(const Duration(seconds: 1), (timer) {
      getPolyPoints();
    });
    _timer3 = Timer.periodic(const Duration(seconds: 10), (timer) {
      getCurrentLocatsion();
    });
  }

  Future<void> addStaticMarkers() async {
    if (widget.reservation.SelectedClient != null) {
      Marker destinationMarker = Marker(
        markerId: const MarkerId('destination'),
        position: LatLng(
          widget.reservation.SelectedClient!.departlat,
          widget.reservation.SelectedClient!.departlong,
        ),
        icon: markerIcon,
      );

      Marker sourceMarker = Marker(
        markerId: const MarkerId('source'),
        position: LatLng(
          widget.reservation.SelectedClient!.arrivlat,
          widget.reservation.SelectedClient!.arrivelong,
        ),
        icon: markerIcon,
      );
      setState(() {
        staticMarkers = [sourceMarker, destinationMarker];
      });
    } else {
      setState(() {
        staticMarkers = [];
      });
    }
  }

  List<LatLng> movePoints(List<LatLng> points, double meters) {
    // Earth's radius in meters
    const double earthRadius = 6378137;

    // Create a random number generator
    final random = Random();

    // Convert meters to radians
    double deltaLat = meters / earthRadius * (180 / pi);

    // Move each point
    List<LatLng> movedPoints = [];
    for (var point in points) {
      // Randomly decide the direction for latitude and longitude
      double randomLat = (random.nextDouble() - 0.5) * 2 * deltaLat;
      double deltaLng =
          meters / (earthRadius * cos(pi * point.latitude / 180)) * (180 / pi);
      double randomLng = (random.nextDouble() - 0.5) * 2 * deltaLng;

      double newLat = point.latitude + randomLat;
      double newLng = point.longitude + randomLng;
      movedPoints.add(LatLng(newLat, newLng));
    }

    return movedPoints;
  }

  Marker? driver;

  void addDynamicMarkers() {
    try {
      List<Marker> dynamicMar = [];

      if (latLngList.isNotEmpty) {
        // Example distance for moving points
        List<LatLng> movedPoints =
            movePoints(latLngList.map((e) => e.values.first).toList(), 10);

        for (int i = 0; i < latLngList.length; i++) {
          final carMap = latLngList[i];
          final carId = carMap.keys.first;
          final latLng = carMap[carId];
          if (latLng != null) {
            final MarkerId markerId = MarkerId('marker_${random()}');

            // Choose marker icon based on vehicle ID
            BitmapDescriptor icon;
            if (carId == '10') {
              icon = caricon;
            } else {
              icon = whitecar;
            }

            dynamicMar.add(
              Marker(
                markerId: markerId,
                position: latLng,
                icon: icon,
              ),
            );
          }
        }
        print("aaaaaaaaaaaaaaaaa5 ${dynamicMar.length}");

        setState(() {
          dynamicMarkers = dynamicMar;
        });
      }
    } catch (e) {
      print("erttttt$e");
    }
  }

  int random() {
    Random random = Random();
    return random
        .nextInt(1000000); // Generates a random integer between 0 and 999999
  }

  Timer? _timer;
  Timer? _timer2;
  Timer? _timer3;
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
    WakelockPlus.enable();

    _getMarkerIcon();
    TaxiComingIcon();
    getUserLocation(context);
    _getMarkerIconCars();
    startAddingMarkers();
    getCurrentLocatsion();
    _loadLanguage();
    _getPinIcon();
    rootBundle.loadString('assets/data/map_styles.json').then((string) {
      _mapStyleString = string;
    });
    super.initState();
  }

  @override
  void dispose() {
    WakelockPlus.disable();

    mapBeingDragged.dispose();
    _controller.future.then((value) {
      value.dispose();
    });
    _timer?.cancel();
    _timer2?.cancel();
    _timer3?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Set<Marker> allMarkers = <Marker>{
      ...staticMarkers,
      ...dynamicMarkers,
    };
    print("ssssssssssssssssssssss5${dynamicMarkers.length}");
    if (currentuser != null) {
      allMarkers.add(currentuser!);
    }
    if (driver != null) {
      allMarkers.add(driver!);
    }
    if (midlleMark != null) {
      allMarkers.add(midlleMark!);
    }
    final Circle circle = Circle(
      circleId: const CircleId('circle_id'),
      center: UserLocation,
      radius: widget.reservation.radiat * 1000,
      fillColor: AppColors.primaryGreenLight.withOpacity(0.3),
      strokeColor: AppColors.primaryGreenDark,
      strokeWidth: 2,
    );
    Set<Circle> temp = {};
    if (widget.reservation.SelectedClient == null) {
      temp.add(circle);
    } /* else {
      temp.add(Circle(
        circleId: CircleId('2'),
        center: LatLng(widget.reservation.SelectedClient!.departlat,
            widget.reservation.SelectedClient!.departlong),
        radius: 300,
        fillColor: Color.fromARGB(255, 14, 113, 194).withOpacity(0.2),
        strokeColor: const Color.fromARGB(255, 14, 113, 194),
        strokeWidth: 2,
      ));
    }*/
    return Stack(
      children: [
        // map
        GoogleMap(
            minMaxZoomPreference: const MinMaxZoomPreference(0, 17),
            padding: EdgeInsets.only(
              bottom: ((SHEET_HEIGHT +
                      (super.widget.userIsOnSelectCarSheet == true
                          ? SHEET_CAR_DIFFERENCE
                          : 0)) *
                  super.widget.screenHeight),
            ),
            zoomControlsEnabled: false,
            initialCameraPosition: const CameraPosition(
              target: LatLng(35.76727, -5.79975),
              zoom: 14,
            ),
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
            compassEnabled: false,
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
              _controller.future.then((value) {
                value.setMapStyle(_mapStyleString);
              });
            },
            onCameraMoveStarted: () {
              mapBeingDragged.value = true;
            },
            onCameraIdle: () async {
              mapBeingDragged.value = false;
              //  getPolyPoints();
              widget.onchaged(
                  _mapChosenLocation.latitude, _mapChosenLocation.longitude);
            },
            onCameraMove: (CameraPosition position) {
              setState(() {
                _mapChosenLocation = position.target;
              });
            },
            circles: temp,
            // polylines
            polylines: polylineCoordinates != []
                ? {
                    Polyline(
                      polylineId: const PolylineId('route'),
                      color: AppColors.primaryGreenDark.withOpacity(0.7),
                      points: polylineCoordinates,
                      width: 4,
                      endCap: Cap.roundCap,
                      startCap: Cap.roundCap,
                    ),
                    if (widget.reservation.start_traject == '0')
                      Polyline(
                        polylineId: const PolylineId('Chauf'),
                        color: const Color.fromARGB(255, 236, 141, 8)
                            .withOpacity(0.7),
                        points: polylineCoordinate2,
                        width: 4,
                        endCap: Cap.roundCap,
                        startCap: Cap.roundCap,
                      ),
                  }
                : {const Polyline(polylineId: PolylineId('polyline'))},

            // markers
            markers: allMarkers),
        /*  Positioned(
          top: 5,
          right: 5,
          child: FloatingActionButton(
            backgroundColor: AppColors.primaryGreenDark,
            onPressed: _moveToCurrentLocation,
            child: Icon(Icons.my_location),
          ),
        ),*/
      ],
    );
  }

  Future<void> _moveToCurrentLocation() async {
    loc.Location location = loc.Location();
    loc.LocationData locationData = await location.getLocation();
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
            target: LatLng(
              locationData.latitude!,
              locationData.longitude!,
            ),
            zoom: 14),
      ),
    );
  }

  Future<void> fetchAddressFromCoordinates() async {
    final response = await http.get(
      Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=${_mapChosenLocation.latitude},${_mapChosenLocation.longitude}&key=AIzaSyDrDqT6d7C4XuQkwmGX4mnet29nw1fEJ7k',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("befor the error");
      final address = data['results'][0]['formatted_address'];
      // print(address);
    }
  }

  // TODO: this function is not yet implemented and is just if you want to get the nearest location
  // ex: street closest to the user location
  Future<void> fetchAndSetNearestLocation() async {
    final GoogleMapController controller = await _controller.future;
    final LatLngBounds visibleRegion = await controller.getVisibleRegion();

    final LatLng center = LatLng(
      (visibleRegion.northeast.latitude + visibleRegion.southwest.latitude) / 2,
      (visibleRegion.northeast.longitude + visibleRegion.southwest.longitude) /
          2,
    );

    final response = await http.get(
      Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?origin=${center.latitude},${center.longitude}&destination=${center.latitude},${center.longitude}&key=AIzaSyDrDqT6d7C4XuQkwmGX4mnet29nw1fEJ7k',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final points = data['routes'][0]['overview_polyline']['points'];

      final result = PolylinePoints().decodePolyline(points);
      // final nearestLocation = result.first;
    }
  }

  Widget fakeMarker({required double awayBy}) {
    return ValueListenableBuilder<bool>(
      valueListenable: mapBeingDragged,
      builder: (BuildContext context, bool value, Widget? child) {
        return Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(
                milliseconds: 200,
              ),
              curve: Curves.easeInOut,
              transform: Matrix4.translationValues(
                  0, value ? -awayBy - MARKER_SIZE : -awayBy - 8, 0),
              child: Center(
                child: Image.asset(
                  'assets/images/icons/pin - Copy.png',
                  height: 54.0,
                ),
              ),
            ),
            // dot
            Transform.translate(
              offset: Offset(0, -awayBy + MARKER_SIZE + 20),
              child: Center(
                child: AnimatedOpacity(
                  opacity: value ? 1.0 : 0.0,
                  duration: const Duration(
                    milliseconds: 100,
                  ),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreenDark.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget CircleMarker() {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: AppColors.primaryGreenDark.withOpacity(0.9),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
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

  void allthetimePermission(BuildContext context) {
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
                const Text(
                  'Update location setting',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Allow us to acess your location all the time so we can keep recommending close drivers",
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false); // Deny button
              },
              child: const Text('Deny'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context, true);
                await per.openAppSettings();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  final bool _locationServiceEnabled = false;

  Future<LatLng> getUserLocation(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // showLocationErrorSnackbar("Location services are disabled.");
      return const LatLng(35.76727, -5.79975);
    }

    return await _getCurrentUserLocation();
  }

  Future<void> _requestLocationService() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Location Service Disabled"),
            content:
                const Text("Please enable location services to use this app."),
            actions: <Widget>[
              ElevatedButton(
                child: const Text("OK"),
                onPressed: () {
                  Navigator.of(context).pop();
                  Geolocator.openLocationSettings();
                },
              ),
            ],
          );
        },
      );
    }
  }

  Future<LatLng> _getCurrentUserLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      _controller.future.then((value) {
        value.animateCamera(
          CameraUpdate.newLatLng(
            LatLng(position.latitude, position.longitude),
          ),
        );
      });
      setState(() {
        UserLocation = LatLng(position.latitude, position.longitude);
      });
      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      print("Error getting user location: $e");
    }
    return const LatLng(35.76727, -5.79975);
  }

  Future<LatLng> showLocationPermissionDialog(BuildContext context) async {
    Completer<LatLng> completer = Completer();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          content: const SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on,
                  size: 50,
                  color: Colors.blue,
                ),
                SizedBox(height: 16),
                Text(
                  'Pour suivre votre position et proposer les chauffeurs les plus proches, autorisez Mojanah à suivre votre position en permanence.',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  "Mojanah suit votre position même lorsque l'application est fermée pour toujours maintenir les informations à jour pour les chauffeurs autour de vous.",
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                completer.complete(const LatLng(0, 0));
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                per.PermissionStatus status =
                    await _requestLocationPermission();
                if (status != per.PermissionStatus.denied &&
                    status != per.PermissionStatus.permanentlyDenied) {
                  LatLng location = await _getCurrentUserLocation();
                  _controller.future.then((value) {
                    value.animateCamera(
                      CameraUpdate.newLatLng(
                        LatLng(location.latitude, location.longitude),
                      ),
                    );
                  });
                  setState(() {
                    UserLocation =
                        LatLng(location.latitude, location.longitude);
                  });
                  // showAllTimePermissionDialog(context);

                  completer.complete(location);
                } else {
                  completer.complete(const LatLng(0, 0));
                }
              },
              child: const Text('Autoriser'),
            ),
          ],
        );
      },
    );
    return completer.future;
  }

  Future<per.PermissionStatus> _requestLocationPermission() async {
    per.PermissionStatus status = await per.Permission.location.request();

    // showAllTimePermissionDialog(context);

    return status;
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
                const Text(
                  'Mettre à jour les paramètres de localisation',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Autorisez-nous à accéder à votre emplacement en permanence afin que nous puissions continuer à recommander des chauffeurs à proximité",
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
              child: const Text('Refuser'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await per.openAppSettings();
              },
              child: const Text('Autoriser'),
            ),
          ],
        );
      },
    );
  }

  Unavailaale(BuildContext context) {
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
                    const SizedBox(
                      height: 20,
                    ),
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16.0),
                        topRight: Radius.circular(16.0),
                      ),
                      child: Image.asset(
                        'assets/images/icons/404-error-icon-design-vector-Photoroom.png', // Replace with your image asset path
                        width: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          translate("La ville n'est pas disponible."),
                          style: const TextStyle(
                            fontSize: 24.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center, // Center-align the text
                        ),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          translate(
                              "Votre ville sera automatiquement internationale."),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16.0,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    ElevatedButton(
                      onPressed: () async {
                        Navigator.of(context).pop();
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
}

class TextMarker {
  final LatLng position;
  final String text;

  TextMarker({required this.position, required this.text});

  Future<Marker> toMarker() async {
    Uint8List markerIcon = await _convertTextToIcon(text);
    return Marker(
      markerId: MarkerId(position.toString()),
      position: position,
      icon: BitmapDescriptor.fromBytes(markerIcon),
    );
  }

  Future<Uint8List> _convertTextToIcon(String text) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    const Size size = Size(300, 100); // Adjust size as needed

    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 50, // Adjust font size as needed
          fontWeight: FontWeight.bold, // Adjust font weight as needed
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout(minWidth: 0, maxWidth: size.width);

    const Offset textOffset = Offset(0, 0); // Adjust offset as needed
    textPainter.paint(canvas, textOffset);

    final ui.Picture picture = pictureRecorder.endRecording();
    final ui.Image img =
        await picture.toImage(size.width.toInt(), size.height.toInt());
    final ByteData? byteData =
        await img.toByteData(format: ui.ImageByteFormat.png);

    if (byteData != null) {
      return byteData.buffer.asUint8List();
    } else {
      // If byteData is null, return an empty list
      return Uint8List(0);
    }
  }
}
