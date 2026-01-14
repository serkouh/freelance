import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:chauffeur/theme/btn_styles.dart';
import 'package:chauffeur/theme/input_styles.dart';

class EditLocation extends StatefulWidget {
  const EditLocation({Key? key}) : super(key: key);

  @override
  _EditLocationState createState() => _EditLocationState();
}

class _EditLocationState extends State<EditLocation> {
  final _formKey = GlobalKey<FormState>();
  String? _cityController;
  late GoogleMapController _mapController;
  LatLng _initialLocation =
      const LatLng(35.760179, -5.804713); // Default initial location

  BitmapDescriptor? markerIcon;
  final List<String> cities = ['City 1', 'City 2', 'City 3', 'City 4'];

  @override
  void initState() {
    super.initState();
    _getMarkerIcon();
  }

  _getMarkerIcon() async {
    markerIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(devicePixelRatio: 2.5),
      'assets/images/icons/1476737.png',
    );
  }

  void _getCurrentLocation() async {
    LocationData? locationData;
    var location = Location();

    try {
      locationData = await location.getLocation();
    } catch (error) {
      print('Could not get the location: $error');
      locationData = null;
    }

    if (locationData != null) {
      setState(() {
        _initialLocation =
            LatLng(locationData!.latitude!, locationData.longitude!);
      });
      _mapController
          .animateCamera(CameraUpdate.newLatLngZoom(_initialLocation, 14.0));
      print("move");
    }
  }

  @override
  void dispose() {
    _cityController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Location'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select your city:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _cityController,
                items: cities.map((String city) {
                  return DropdownMenuItem<String>(
                    value: city,
                    child: Text(city),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _cityController = value!;
                  });
                },
                decoration: InputStyles.primaryInputDecoration(
                  prefixIcon: Icons.location_city,
                  hintText: 'Select City',
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please select a city';
                  }
                  // Add custom validation logic here if needed
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Container(
                height: MediaQuery.of(context).size.height * 0.5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: Colors.grey),
                ),
                child: GoogleMap(
                  onMapCreated: (GoogleMapController controller) {
                    _mapController = controller;
                    _getCurrentLocation();
                  },
                  initialCameraPosition: CameraPosition(
                    target: _initialLocation,
                    zoom: 14.0,
                  ),
                  onTap: (LatLng location) {
                    setState(() {
                      _initialLocation = location;
                    });
                  },
                  markers: <Marker>{
                    Marker(
                      markerId: const MarkerId('selected-location'),
                      position: _initialLocation,
                      draggable: true,
                      icon: markerIcon ?? BitmapDescriptor.defaultMarker,
                      onDragEnd: (LatLng newLocation) {
                        setState(() {
                          _initialLocation = newLocation;
                        });
                      },
                    ),
                  },
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: BtnStyles.primaryBtn(),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            // All fields are valid, perform location update logic here
                          }
                        },
                        child: const Text('Enregistrer'),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
