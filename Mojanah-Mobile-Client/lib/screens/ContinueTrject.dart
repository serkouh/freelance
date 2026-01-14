import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/widgets/app_drawer.dart';
import 'package:mojanah/widgets/bottom_select_sheet.dart';
import 'package:mojanah/widgets/drawer_toggle.dart';
import 'package:mojanah/widgets/map_widget.dart';

class ContinueTrajectScreen extends StatefulWidget {
  ReservationHandler reservation;

  ContinueTrajectScreen({
    super.key,
    required this.reservation,
  });

  @override
  State<ContinueTrajectScreen> createState() => _ContinueTrajectScreenState();
}

class _ContinueTrajectScreenState extends State<ContinueTrajectScreen> {
  bool userIsOnSelectCarSheet = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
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
                      await widget.reservation
                          .setPickUpLocation(latitude, longitude, null);
                      if (widget.reservation.step == 0) {
                        widget.reservation.depart = LatLng(latitude, longitude);
                      } else if (widget.reservation.step == 1) {
                        widget.reservation.arrive = LatLng(latitude, longitude);
                      }
                      setState(() {});
                    },
                    reservation: widget.reservation,
                    screenHeight: constraints.maxHeight,
                    userIsOnSelectCarSheet: userIsOnSelectCarSheet,
                  ),
                );
              },
            ),
            const DrawerToggle(),
            BottomSelectSheet(
              Continue: 'no',
              userIsOnSelectCarSheet: userIsOnSelectCarSheet,
              step: 4,
              updatestep: (value) {
                widget.reservation.changestep(value);
                if (value == 2) {
                  setState(() {
                    userIsOnSelectCarSheet = true;
                  });
                } else {
                  setState(() {});
                }
              },
              reservation: widget.reservation,
              onarrive: (address, latitude, longitude) {
                widget.reservation
                    .storeAddressarrive(address, latitude, longitude);
                widget.reservation.selected = true;
              },
              ondepart: (address, latitude, longitude) {
                widget.reservation
                    .storeAddressdepart(address, latitude, longitude);
                widget.reservation.selected = true;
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
      PointLatLng(widget.reservation.address_depart!.latitude,
          widget.reservation.address_depart!.longitude),
      PointLatLng(widget.reservation.address_arrive!.latitude,
          widget.reservation.address_arrive!.longitude),
    );

    print("well done code");

    if (result.points.isNotEmpty) {
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
    }
  }
}
