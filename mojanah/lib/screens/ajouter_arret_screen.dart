import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/font_sizes.dart';
import 'package:mojanah/utils/constants/sizes.dart';

class AjouterArretScreen extends StatefulWidget {
  final ReservationHandler reservation;

  const AjouterArretScreen({
    Key? key,
    required this.reservation,
  }) : super(key: key);

  @override
  State<AjouterArretScreen> createState() => _AjouterArretScreenState();
}

class _AjouterArretScreenState extends State<AjouterArretScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  late String _mapStyleString;
  ValueNotifier<bool> mapBeingDragged = ValueNotifier(false);
  LatLng _mapChosenLocation = const LatLng(35.76727, -5.79975);

  @override
  void initState() {
    rootBundle.loadString('assets/data/map_styles.json').then((string) {
      _mapStyleString = string;
    });
    super.initState();
  }

  @override
  void dispose() {
    mapBeingDragged.dispose();
    _controller.future.then((value) {
      value.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            padding: const EdgeInsets.only(
              bottom: 68,
            ),
            zoomControlsEnabled: false,
            initialCameraPosition: const CameraPosition(
              target: LatLng(35.76727, -5.79975), // Morocco, Tanger
              zoom: 17.0,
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
            },
            // get map center
            onCameraMove: (CameraPosition position) {
              setState(() {
                _mapChosenLocation = position.target;
              });
            },
            // markers: {
            //   Marker(
            //     markerId: const MarkerId('1'),
            //     position: _mapChosenLocation,
            //   ),
            // },
          ),
          // fake marker
          fakeMarker(),
          // back button
          backBtn(),
          // bottom btn
          bottomBtn(),
        ],
      ),
    );
  }

  Widget bottomBtn() {
    return Positioned(
        bottom: 12,
        left: 12,
        right: 12,
        child: SizedBox(
          width: double.infinity,
          child: Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    //  openSearchBox();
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
                          Icons.location_on_outlined,
                          size: 28,
                          color: AppColors.primaryGreenDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // this is the selected location text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Emplacement sélectionné',
                              style: TextStyle(
                                fontSize: FontSizes.large,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade900,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              widget.reservation.getAddressArriveText(),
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
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // this is the button of confirm location
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: BtnStyles.primaryBtn(borderRadius: 12.0),
                    child: const Text(
                      'Ajouter cet arrêt',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Widget backBtn() {
    return Positioned(
      top: 48,
      left: 12,
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pop();
        },
        child: Container(
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_back,
            color: AppColors.primaryGreenDark,
          ),
        ),
      ),
    );
  }

  Widget fakeMarker() {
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
              transform: Matrix4.translationValues(0,
                  value ? -MARKER_SIZE * 2 - 36 : -(MARKER_SIZE * 2 + 20), 0),
              child: Center(
                child: Image.asset(
                  'assets/images/icons/pin.png',
                  height: 54.0,
                ),
              ),
            ),
            // dot
            Transform.translate(
              offset: const Offset(0, -MARKER_SIZE / 2 - 26),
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
}
