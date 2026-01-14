
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/widgets/app_drawer.dart';
import 'package:mojanah/widgets/bottom_select_sheet.dart';
import 'package:mojanah/widgets/drawer_toggle.dart';
import 'package:mojanah/widgets/map_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool userIsOnSelectCarSheet = false;
  late ReservationHandler reservation;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    reservation = ReservationHandler();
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
                      await reservation.setPickUpLocation(
                          latitude, longitude, null);
                      if (reservation.step == 0) {
                        reservation.depart = LatLng(latitude, longitude);
                      } else if (reservation.step == 1) {
                        reservation.arrive = LatLng(latitude, longitude);
                      }
                      setState(() {});
                    },
                    reservation: reservation,
                    screenHeight: constraints.maxHeight,
                    userIsOnSelectCarSheet: userIsOnSelectCarSheet,
                  ),
                );
              },
            ),
            const DrawerToggle(),
            BottomSelectSheet(
              Continue: 'yes',
              userIsOnSelectCarSheet: userIsOnSelectCarSheet,
              updatestep: (value) {
                reservation.changestep(value);
                if (value == 2) {
                  setState(() {
                    userIsOnSelectCarSheet = true;
                  });
                } else {
                  setState(() {});
                }
              },
              reservation: reservation,
              onarrive: (address, latitude, longitude) {
                reservation.storeAddressarrive(address, latitude, longitude);
                reservation.selected = true;
              },
              ondepart: (address, latitude, longitude) {
                reservation.storeAddressdepart(address, latitude, longitude);
                reservation.selected = true;
              },
              onCarSelectSheet: () {
                setState(
                  () {
                    userIsOnSelectCarSheet = true;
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

  Future<void> getPolyPoints(
    ReservationHandler reservation,
  ) async {
    List<LatLng> polylineCoordinates = [];

    PolylinePoints polylinePoints = PolylinePoints();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      'AIzaSyDrDqT6d7C4XuQkwmGX4mnet29nw1fEJ7k',
      PointLatLng(reservation.address_depart!.latitude,
          reservation.address_depart!.longitude),
      PointLatLng(reservation.address_arrive!.latitude,
          reservation.address_arrive!.longitude),
    );

    print("well done code");

    if (result.points.isNotEmpty) {
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
    }
  }
}

class DialogItem {
  final BuildContext context;
  final String message;
  final String title;
  final String type;

  const DialogItem({
    required this.context,
    required this.message,
    this.title = '', // Set default value for optional title
    this.type = '', // Set default value for optional type
  });
}
