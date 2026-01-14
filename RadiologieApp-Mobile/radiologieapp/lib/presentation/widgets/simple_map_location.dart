import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SimpleMapLocation extends StatelessWidget {
  const SimpleMapLocation({
    super.key,
    required this.location,
    this.zoom = 13.0,
  });

  final LatLng location;
  final double zoom;

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      myLocationEnabled: true,
      zoomControlsEnabled: false,
      initialCameraPosition: CameraPosition(
        target: location,
        zoom: zoom,
      ),
      compassEnabled: false,

      /// markers
      markers: {
        Marker(
          markerId: const MarkerId('1'),
          position: location,
        ),
      },
    );
  }
}
