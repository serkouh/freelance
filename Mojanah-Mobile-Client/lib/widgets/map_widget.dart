import 'dart:async';
import 'dart:convert';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:location/location.dart' as loc;
import 'package:mojanah/backend/handlers/ProfileHandler.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/mapchecker.dart';
import 'package:mojanah/backend/handlers/places.dart';
import 'package:mojanah/screens/home_screen.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/utils/constants/sizes.dart';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'package:permission_handler/permission_handler.dart' as per;
import 'dart:ui' as ui;

import 'package:mojanah/utils/constants/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  late String _mapStyleString;
  final Completer<GoogleMapController> _controller = Completer();

  LatLng _mapChosenLocation =
      const LatLng(35.76727, -5.79975); // Morocco, Tanger
  ValueNotifier<bool> mapBeingDragged = ValueNotifier(false);
  // source location
  Marker? Driver;
  // destination location
  // polyline coordinates
  List<LatLng> polylineCoordinates = [];
  List<LatLng> polylineCoordinate2 = [];
  List<LatLng> Initlial = [];
  late BitmapDescriptor markerIcon;
  late BitmapDescriptor caricon;
  late BitmapDescriptor whitecar;
  late BitmapDescriptor texiIcon;
  BitmapDescriptor PinIcon = BitmapDescriptor.defaultMarker;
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
    Map<String, LatLng> temp = await fetchallCloseCars();
    setState(() {
      latLngList = temp;
    });
  }

  Set<Marker> _markers = {};
  Set<Circle> _circles = {};

  Future<void> createCirclesAndMarkers() async {
    final List<Map<String, dynamic>> places =
        await widget.reservation.GetPlaces();
    final Set<Marker> markers = {};
    final Set<Circle> circles = {};

    for (var place in places) {
      final String depart = place['name'];
      final LatLng latLng = place['location'];

      BitmapDescriptor markerIcon;

      if (depart.toLowerCase().contains('gare')) {
        // Use train icon for stations containing 'gare'
        markerIcon = await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(devicePixelRatio: 1),
          'assets/images/icons/565410.png',
        );
      } else if (depart.toLowerCase().contains('airport')) {
        markerIcon = await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(devicePixelRatio: 1),
          'assets/images/icons/airport-512.png',
        );
      } else {
        markerIcon = await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(devicePixelRatio: 1),
          'assets/images/icons/location-define-icon-2048x2048-cbzzr4qw.png',
        );
      }

      markers.add(
        Marker(
          markerId: MarkerId(depart),
          position: LatLng(latLng.latitude, latLng.longitude),
          infoWindow: InfoWindow(title: depart),
          icon: markerIcon,
        ),
      );

      circles.add(
        Circle(
          circleId: CircleId(depart),
          center: LatLng(latLng.latitude, latLng.longitude),
          radius:
              double.parse(place['zone']) * 1000, // Adjust the radius as needed
          fillColor: Colors.blue.withOpacity(0.5),
          strokeColor: Colors.blue,
          strokeWidth: 2,
        ),
      );
    }

    setState(() {
      _markers = markers;
      _circles = circles;
    });
  }

  Future<LatLng> getlocalisation() async {
    return await getUserLocation(context);
  }

  Timer? _timer;
  LatLng? currentloc;
  void getCurrentLocation() async {
    LatLng currentloc = await getlocalisation();

    _controller.future.then((value) {
      value.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(currentloc.latitude, currentloc.longitude),
        ),
      );
    });
    currentloc = LatLng(currentloc.latitude, currentloc.longitude);

    ProfileHandler().updategeolocation(
        currentloc.latitude.toString(), currentloc.longitude.toString());

    _timer4 = Timer.periodic(const Duration(seconds: 60), (timer) async {
      loc.Location location = loc.Location();
      loc.LocationData locationData = await location.getLocation();
      ProfileHandler().updategeolocation(
          locationData.latitude.toString(), locationData.longitude.toString());
    });
    if (widget.reservation.depart == const LatLng(0, 0)) {
      String Bonjour = await widget.reservation
          .setdepartLocation(currentloc.latitude, currentloc.longitude, null);

      widget.reservation.depart =
          LatLng(currentloc.latitude, currentloc.longitude);

      widget.reservation.fetchSavedLocations(createPlace(
          coordinates: Place.parseCoordinatesFromLatlin(
            LatLng(currentloc.latitude, currentloc.longitude),
          ),
          address: Bonjour));
    }
    setState(() {});
    Timer(const Duration(seconds: 5), () {
      getPolyPointsDistance();
    });
  }

  Place createPlace({Map<String, double>? coordinates, String? address}) {
    final DateTime now = DateTime.now();
    print(
        "s66666666666666666666666666666666${widget.reservation.address_depart!.latitude}");
    return Place(
      id: -1,
      label: "Votre position",
      address: address ?? "Votre position",
      coordinates: coordinates,
      userId: -1,
      createdAt: now,
      updatedAt: now,
      deletedAt: now,
    );
  }

  bool isGoogleMap = true;

  void checkGMSAvailability() async {
    bool available = await isGooglePlayServicesAvailable();
    setState(() {
      isGoogleMap = available;
    });
  }

  void getPolyPoints() async {
    addStaticMarkers();
    if (widget.reservation.address_depart == null ||
        widget.reservation.address_arrive == null ||
        widget.reservation.step < 2) {
      setState(() {
        //     dynamicMarkers = [];
        polylineCoordinates = [];
      });

      return;
    }

    if (polylineCoordinates.isEmpty && widget.reservation.step > 1) {
      do {
        PolylinePoints polylinePoints = PolylinePoints();

        PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
          distanceApiKey,
          PointLatLng(widget.reservation.address_depart!.latitude,
              widget.reservation.address_depart!.longitude),
          PointLatLng(widget.reservation.address_arrive!.latitude,
              widget.reservation.address_arrive!.longitude),
        );

        if (result.points.isNotEmpty) {
          polylineCoordinates = [];
          for (var point in result.points) {
            polylineCoordinates.add(LatLng(point.latitude, point.longitude));
          }

          _controller.future.then((value) {
            value.animateCamera(
              CameraUpdate.newLatLngZoom(
                LatLng(widget.reservation.address_depart!.latitude,
                    widget.reservation.address_depart!.longitude),
                14,
              ),
            );
          });
          if (polylineCoordinates.length > 5 &&
              widget.reservation.address_depart != null) {
            midlleMark = await TextMarker(
              position: polylineCoordinates[
                  int.parse((polylineCoordinates.length ~/ 2).toString())],
              text: "${widget.reservation.timetraject} min",
            ).toMarker();
          }
        } else {}
        setState(() {});
      } while (polylineCoordinates.isEmpty);
    } else if (widget.reservation.step < 2) {
      polylineCoordinates = [];
    }
  }

  void getPolyPointsDistance() async {
    LatLng temp = await widget.reservation.GetCurrentDriver();
    Driver = Marker(
      markerId: const MarkerId('Driver'),
      position: temp,
      icon: texiIcon,
    );
    if (widget.reservation.address_depart == null ||
        widget.reservation.address_arrive == null ||
        widget.reservation.allchauffeurs.isEmpty) {
      setState(() {
        polylineCoordinate2 = [];
      });
      return;
    }
    PolylinePoints polylinePoints = PolylinePoints();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      distanceApiKey,
      PointLatLng(widget.reservation.allchauffeurs[0].latitude,
          widget.reservation.allchauffeurs[0].lontitude),
      PointLatLng(widget.reservation.address_depart!.latitude,
          widget.reservation.address_depart!.longitude),
    );
    print("////////////////////////////////////////////++++ hna");
    if (result.points.isNotEmpty) {
      polylineCoordinate2 = [];
      for (var point in result.points) {
        polylineCoordinate2.add(LatLng(point.latitude, point.longitude));
      }
    }
    setState(() {});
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

  List<Marker> staticMarkers = [];
  List<Marker> dynamicMarkers = [];
  Timer? _timer4;
  Timer? _timer2;

  void startAddingMarkers() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      addDynamicMarkers();
    });

    _timer2 = Timer.periodic(const Duration(seconds: 2), (timer) {
      getPolyPoints();
    });
    _timer4 = Timer.periodic(const Duration(seconds: 20), (timer) {
      getPolyPointsDistance();
    });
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
    List<Marker> dynamicMar = [];

    if (latLngList.isNotEmpty) {
      // Example distance for moving points
      List<LatLng> movedPoints = movePoints(latLngList.values.toList(), 10);

      dynamicMar = latLngList.entries.map((entry) {
        final carId = entry.key;
        final latLng = entry.value;

        final MarkerId markerId =
            MarkerId('marker_${latLng.latitude}_${latLng.longitude}');

        // Choose marker icon based on vehicle ID
        BitmapDescriptor icon;
        if (carId == '10') {
          icon = caricon;
        } else {
          icon = whitecar;
        }

        return Marker(
          markerId: markerId,
          position: latLng,
          icon: icon,
        );
      }).toList();

      setState(() {
        dynamicMarkers = dynamicMar;
      });
    }
  }

  Future<void> addStaticMarkers() async {
    Marker? destinationMarker;

    if (widget.reservation.step > 0) {
      destinationMarker = Marker(
        markerId: const MarkerId('destination'),
        position: LatLng(
          widget.reservation.address_arrive!.latitude,
          widget.reservation.address_arrive!.longitude,
        ),
        icon: markerIcon,
      );
      if (LatLng(
            widget.reservation.arrive.latitude,
            widget.reservation.arrive.longitude,
          ) !=
          LatLng(
            widget.reservation.address_arrive!.latitude,
            widget.reservation.address_arrive!.longitude,
          )) {
        _controller.future.then((value) {
          value.animateCamera(
            CameraUpdate.newLatLng(
              LatLng(widget.reservation.address_arrive!.latitude,
                  widget.reservation.address_arrive!.longitude),
            ),
          );
        });
        widget.reservation.arrive = LatLng(
          widget.reservation.address_arrive!.latitude,
          widget.reservation.address_arrive!.longitude,
        );
      }
    }
    if (widget.reservation.step > -1) {
      Marker sourceMarker = Marker(
        markerId: const MarkerId('source'),
        position: LatLng(
          widget.reservation.address_depart!.latitude,
          widget.reservation.address_depart!.longitude,
        ),
        icon: markerIcon,
      );

      if (LatLng(
            widget.reservation.depart.latitude,
            widget.reservation.depart.longitude,
          ) !=
          LatLng(
            widget.reservation.address_depart!.latitude,
            widget.reservation.address_depart!.longitude,
          )) {
        _controller.future.then((value) {
          value.animateCamera(
            CameraUpdate.newLatLng(
              LatLng(widget.reservation.address_depart!.latitude,
                  widget.reservation.address_depart!.longitude),
            ),
          );
        });
        widget.reservation.depart = LatLng(
          widget.reservation.address_depart!.latitude,
          widget.reservation.address_depart!.longitude,
        );
      }

      setState(() {
        staticMarkers = [sourceMarker];
        if (destinationMarker != null) {
          staticMarkers.add(destinationMarker);
        }
        if (Driver != null) {
          staticMarkers.add(Driver!);
        }
      });

      setState(() {});
    } else if (staticMarkers.isNotEmpty) {
      setState(() {
        staticMarkers = [];
      });
    }
  }

  Map<String, LatLng> latLngList = {};

  @override
  void initState() {
    checkGMSAvailability();
    _getPinIcon();
    _getMarkerIcon();
    TaxiComingIcon();
    getCurrentLocation();
    _getMarkerIconCars();
    createCirclesAndMarkers();

    startAddingMarkers();

    rootBundle.loadString('assets/data/map_styles.json').then((string) {
      _mapStyleString = string;
    });
    super.initState();
  }

  @override
  void didUpdateWidget(covariant MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.userIsOnSelectCarSheet != widget.userIsOnSelectCarSheet) {
      if (widget.userIsOnSelectCarSheet == true) {
        print('user is on select car sheet: ${widget.userIsOnSelectCarSheet}');

        LatLng southwest = LatLng(
          min(widget.reservation.address_arrive!.latitude,
              widget.reservation.address_depart!.latitude),
          min(widget.reservation.address_arrive!.longitude,
              widget.reservation.address_depart!.longitude),
        );
        // Set the northeast corner to be the location with the higher latitude
        LatLng northeast = LatLng(
          max(widget.reservation.address_arrive!.latitude,
              widget.reservation.address_depart!.latitude),
          max(widget.reservation.address_arrive!.longitude,
              widget.reservation.address_depart!.longitude),
        );

        _controller.future.then((value) {
          value.animateCamera(CameraUpdate.newLatLngBounds(
            LatLngBounds(
              southwest: southwest,
              northeast: northeast,
            ),
            120,
          ));
        });
      }
    }
  }

  @override
  void dispose() {
    mapBeingDragged.dispose();
    _controller.future.then((value) {
      value.dispose();
    });
    _timer?.cancel();
    _timer2?.cancel();
    _timer4?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Set<Marker> allMarkers = <Marker>{...staticMarkers, ...dynamicMarkers};

    if (midlleMark != null) {
      allMarkers.add(midlleMark!);
    }
    allMarkers.addAll(_markers);
    if (widget.reservation.step < 2 && currentloc != null) {
      final MarkerId markerId =
          MarkerId('marker_${_mapChosenLocation.latitude}');

      Marker temp = Marker(
        markerId: markerId,
        position: widget.reservation.step == -1
            ? LatLng(currentloc!.latitude, currentloc!.longitude)
            : LatLng(_mapChosenLocation.latitude, _mapChosenLocation.longitude),
        icon: PinIcon,
      );

      allMarkers.add(temp);
    }
    /* Set<huawei_maps.Marker> huaweiMarkers =
        allMarkers.map(convertGoogleMarkerToHuaweiMarker).toSet();*/

    return Stack(
      children: [
        GoogleMap(
            myLocationEnabled: true,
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
              zoom: 13,
            ),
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

              if (widget.reservation.selected) {
                widget.reservation.selected = false;
              } else {
                widget.onchaged(
                    _mapChosenLocation.latitude, _mapChosenLocation.longitude);
              }
            },
            onCameraMove: (CameraPosition position) {
              setState(() {
                _mapChosenLocation = position.target;
              });
            },
            circles: _circles,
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
                    if (polylineCoordinate2.length > 3)
                      Polyline(
                        polylineId: const PolylineId('Chauf'),
                        color: const Color.fromARGB(255, 236, 141, 8),
                        points: polylineCoordinate2,
                        width: 4,
                        endCap: Cap.squareCap,
                        startCap: Cap.squareCap,
                      ),
                  }
                : {const Polyline(polylineId: PolylineId('polyline'))},
            markers: allMarkers)
        /* : huawei_maps.HuaweiMap(
                minMaxZoomPreference: const huawei_maps.MinMaxZoomPreference(0, 17),
                padding: EdgeInsets.only(
                  bottom: ((SHEET_HEIGHT +
                          (widget.userIsOnSelectCarSheet
                              ? SHEET_CAR_DIFFERENCE
                              : 0)) *
                      widget.screenHeight),
                ),
                zoomControlsEnabled: false,
                initialCameraPosition: const huawei_maps.CameraPosition(
                  target: huawei_maps.LatLng(35.76727, -5.79975),
                  zoom: 13,
                ),
                compassEnabled: false,
                onMapCreated: (huawei_maps.HuaweiMapController controller) {
                  _huaweiMapController.complete(controller);
                  _huaweiMapController.future.then((value) {
                    value.setMapStyle(_mapStyleString);
                  });
                },
                onCameraMoveStarted: (value) {
                  mapBeingDragged.value = true;
                },
                onCameraIdle: () async {
                  mapBeingDragged.value = false;

                  if (widget.reservation.selected) {
                    widget.reservation.selected = false;
                  } else {
                    widget.onchaged(_mapChosenLocation.latitude,
                        _mapChosenLocation.longitude);
                  }
                },
                onCameraMove: (huawei_maps.CameraPosition position) {
                  setState(() {
                    _mapChosenLocation =
                        LatLng(position.target.lat, position.target.lng);
                  });
                },
                polylines: polylineCoordinates.isNotEmpty
                    ? {
                        huawei_maps.Polyline(
                          polylineId: const huawei_maps.PolylineId('route'),
                          color: AppColors.primaryGreenDark.withOpacity(0.7),
                          points: polylineCoordinates
                              .map((point) => huawei_maps.LatLng(
                                  point.latitude, point.longitude))
                              .toList(),
                          width: 4,
                          endCap: huawei_maps.Cap.roundCap,
                          startCap: huawei_maps.Cap.roundCap,
                        ),
                        huawei_maps.Polyline(
                          polylineId: const huawei_maps.PolylineId('Chauf'),
                          color: const Color.fromARGB(255, 236, 141, 8),
                          points: polylineCoordinate2
                              .map((point) => huawei_maps.LatLng(
                                  point.latitude, point.longitude))
                              .toList(),
                          width: 4,
                          endCap: huawei_maps.Cap.squareCap,
                          startCap: huawei_maps.Cap.squareCap,
                        ),
                      }
                    : {},
                markers: huaweiMarkers,
              )*/
        ,
        Positioned(
          top: 5,
          right: 5,
          child: FloatingActionButton(
            backgroundColor: AppColors.primaryGreenDark,
            onPressed: _moveToCurrentLocation,
            child: const Icon(Icons.my_location),
          ),
        ),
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
    }
  }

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
                  'Mettre à jour les paramètres de localisation',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Autorisez-nous à accéder à votre emplacement en tout temps afin que nous puissions continuer à recommander des chauffeurs à proximité",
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

  Future<LatLng> getUserLocation(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      showLocationErrorSnackbar("Location services are disabled.");
      Future.delayed(const Duration(seconds: 3), () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
          (Route<dynamic> route) => false,
        );
      });
      return const LatLng(35.76727, -5.79975);
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return await showLocationPermissionDialog(context);
    }

    return await _getCurrentUserLocation();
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
        currentloc = LatLng(position.latitude, position.longitude);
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
                    currentloc = LatLng(location.latitude, location.longitude);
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

    //showAllTimePermissionDialog(context);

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

  Future<Map<String, LatLng>> fetchallCloseCars() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    final Map<String, dynamic> body = {
      "client_id": userId,
    };
    print(userId);
    print("*************************************************************0000");
    try {
      final http.Response response = await http.post(
        Uri.parse("$apiurl/connectClinetScan"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );

      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> json = jsonDecode(response.body);
        Map<String, LatLng> carLocationMap = {};

        print(
            "*************************************************************${json['vehicules']}");

        if (json.containsKey('vehicules')) {
          List<dynamic> vehicules = json['vehicules'];

          for (var vehicule in vehicules) {
            if (vehicule.containsKey('user')) {
              String carId =
                  vehicule['category_id'].toString(); // Extract car ID
              var chauffeur = vehicule['user'];

              if (chauffeur.containsKey('location')) {
                // Extract latitude and longitude values
                Map<String, dynamic> location =
                    jsonDecode(chauffeur['location']);
                double lat = double.parse(location['lat'].toString());
                double lng = double.parse(location['long'].toString());

                // Store in the map with car ID as the key and LatLng as the value
                carLocationMap[carId] = LatLng(lat, lng);
              }
            }
          }
        }

        // Print the map to verify
        print(carLocationMap);
        return carLocationMap;
      } else {
        print(response.body);
      }
      print('API call successful');
      return {};
    } catch (error) {
      print('Failed to make the API call: $error');
      return {};
    }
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
