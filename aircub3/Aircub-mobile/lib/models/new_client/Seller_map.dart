import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapDialog extends StatelessWidget {
  final double latitude;
  final double longitude;

  MapDialog({required this.latitude, required this.longitude});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 50.0),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(
                latitude, longitude), // Use provided latitude and longitude
            zoom: 15,
          ),
          markers: Set<Marker>.of([
            Marker(
              markerId: MarkerId("marker_1"),
              position: LatLng(
                  latitude, longitude), // Use provided latitude and longitude
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRed,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
