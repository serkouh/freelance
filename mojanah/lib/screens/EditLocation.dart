import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:mojanah/backend/handlers/ProfileHandler.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mojanah/utils/constants/variables.dart';

class EditLocation extends StatefulWidget {
  const EditLocation({Key? key}) : super(key: key);

  @override
  _EditLocationState createState() => _EditLocationState();
}

class _EditLocationState extends State<EditLocation> {
  final _formKey = GlobalKey<FormState>();
  late GoogleMapController _mapController;
  LatLng _initialLocation =
      const LatLng(35.760179, -5.804713); // Default initial location
  String _address = '';
  BitmapDescriptor? markerIcon;
  final ProfileHandler _profileHandler = ProfileHandler();
  List<City> cities = [];
  City? _cityController;

  Future<void> _fetchCitiesAndUpdateList() async {
    try {
      await _profileHandler.fetchCities();
      setState(() {
        cities = _profileHandler.cities;
      });
    } catch (e) {
      print('Error fetching cities: $e');
      // Handle error
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchCitiesAndUpdateList();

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
      _getAddressFromCoordinates(_initialLocation);

      _mapController
          .animateCamera(CameraUpdate.newLatLngZoom(_initialLocation, 14.0));
      print("move");
    }
  }

  Future<void> _getAddressFromCoordinates(LatLng coordinates) async {
    final apiKey = distanceApiKey;
    final url =
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=${coordinates.latitude},${coordinates.longitude}&key=$apiKey';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final results = jsonData['results'] as List<dynamic>;
        if (results.isNotEmpty) {
          final addressComponents = results[0]['formatted_address'];
          setState(() {
            _address = addressComponents;
          });
        } else {
          throw Exception('No address found for the given coordinates.');
        }
      } else {
        throw Exception(
            'Failed to fetch address. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting address: $e');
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
        backgroundColor: AppColors.primaryGreenDark,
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
                "Sélectionnez votre ville :",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<City>(
                value: _cityController,
                items: cities.map((City city) {
                  return DropdownMenuItem<City>(
                    value: city,
                    child: Text(city.label),
                  );
                }).toList(),
                onChanged: (City? value) {
                  setState(() {
                    _cityController = value!;
                  });
                },
                decoration: InputStyles.primaryInputDecoration(
                  prefixIcon: Icons.location_city,
                  hintText: "Sélectionner la ville",
                ),
                validator: (value) {
                  if (value == null) {
                    return "Veuillez sélectionner une ville";
                  }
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
                    _getAddressFromCoordinates(_initialLocation);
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
              const SizedBox(height: 8),
              Text(
                _address,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: BtnStyles.primaryBtn(),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _profileHandler.updateLocation(
                          _cityController!.id,
                          _initialLocation.latitude.toString(),
                          _initialLocation.latitude.toString());
                    }
                  },
                  child: const Text("Enregistrer"),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
