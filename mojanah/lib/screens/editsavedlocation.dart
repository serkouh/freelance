import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:location/location.dart';
import 'package:mojanah/backend/handlers/ProfileHandler.dart';
import 'package:mojanah/backend/handlers/TranslationFile.dart';
import 'package:mojanah/backend/handlers/places.dart';
import 'package:mojanah/screens/profile_screen.dart';
import 'package:mojanah/theme/app_colors.dart';
import 'package:mojanah/theme/btn_styles.dart';
import 'package:mojanah/theme/input_styles.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mojanah/utils/constants/variables.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

class editsavedlocation extends StatefulWidget {
  final Place place;
  const editsavedlocation({Key? key, required this.place}) : super(key: key);

  @override
  _editsavedlocationState createState() => _editsavedlocationState();
}

class _editsavedlocationState extends State<editsavedlocation> {
  final TextEditingController _searchController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  City? _cityController;
  late GoogleMapController _mapController;
  LatLng _initialLocation = const LatLng(35.760179, -5.804713);
  String _address = '';
  BitmapDescriptor? markerIcon;
  final ProfileHandler _profileHandler = ProfileHandler();
  List<City> cities = [];

  Future<void> _fetchCitiesAndUpdateList() async {
    try {
      await _profileHandler.fetchCities();
      setState(() {
        cities = _profileHandler.cities;
      });
    } catch (e) {
      print('Error fetching cities: $e');
    }
  }

  final FocusNode _placeNumberFocusNode = FocusNode();
  final FocusNode _locationFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _fetchCitiesAndUpdateList();
    _loadLanguage();
    _getMarkerIcon();
    _placeNumberFocusNode.addListener(() {
      // Check if the focus node lost focus
      if (!_placeNumberFocusNode.hasFocus) {
        // Unfocus the text field
        _placeNumberFocusNode.unfocus();
      }
    });
    _placeNumberController.text = widget.place.label;
    _searchController.text = widget.place.address;
    _initialLocation = LatLng(widget.place.coordinates?['lat'] ?? 0,
        widget.place.coordinates?['long'] ?? 0);
    _address = widget.place.address;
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

  final TextEditingController _placeNumberController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        title: Text(translate('Editer location')),
      ),
      body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translate("Nomer cette place :"),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    focusNode: _placeNumberFocusNode,
                    controller: _placeNumberController,
                    decoration: InputStyles.primaryInputDecoration(
                      hintText: translate('Nomer votre place'),
                      prefixIcon: Icons.person_outline, // Change the icon here
                    ),
                    onFieldSubmitted: (_) {
                      _placeNumberFocusNode.unfocus();
                      FocusScope.of(context).requestFocus(_locationFocusNode);
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return translate('Please enter your place number');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    translate("Sélectionnez votre emplacement :"),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: GooglePlaceAutoCompleteTextField(
                      focusNode: _locationFocusNode,
                      textEditingController: _searchController,
                      googleAPIKey: distanceApiKey,
                      inputDecoration: InputStyles.primaryInputDecoration(
                          hintText: translate('Search for a location'),
                          prefixIcon: Icons.search),
                      debounceTime: 800, // Adjust debounce time as needed
                      countries: const ["ma"],
                      isLatLngRequired:
                          true, // if you required coordinates from place detail
                      getPlaceDetailWithLatLng: (Prediction prediction) {
                        print('Address: ${prediction.description}');
                        print('Latitude: ${prediction.lat.toString()}');
                        print('Longitude: ${prediction.lng.toString()}');
                        if (prediction.lat != null && prediction.lng != null) {
                          final double lat =
                              double.tryParse(prediction.lat.toString()) ?? 0.0;
                          final double lng =
                              double.tryParse(prediction.lng.toString()) ?? 0.0;
                          _mapController
                              .animateCamera(CameraUpdate.newLatLngZoom(
                            LatLng(lat, lng),
                            14.0,
                          ));
                          setState(() {
                            _initialLocation = LatLng(lat, lng);
                          });
                        }

                        print("placeDetails${prediction.lng}");
                      },

                      itemClick: (Prediction prediction) {
                        _locationFocusNode.unfocus();
                        _searchController.text = prediction.description ?? "";
                        _searchController.selection =
                            TextSelection.fromPosition(TextPosition(
                                offset: prediction.description?.length ?? 0));
                      },
                      itemBuilder: (context, index, Prediction prediction) {
                        return Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.time_to_leave_outlined,
                                size: 28,
                                color: AppColors.primaryGreenDark,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prediction.description ?? "",
                                      style: TextStyle(
                                        fontSize:
                                            16, // Adjust font size as needed
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade900,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      prediction.description ?? "",
                                      style: TextStyle(
                                        fontSize:
                                            14, // Adjust font size as needed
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
                        );
                      },
                      seperatedBuilder: const Divider(),
                      isCrossBtnShown: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(
                      height: 0,
                      thickness: 1,
                      color: Colors.grey.shade200,
                    ),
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
                        _mapController.animateCamera(
                            CameraUpdate.newLatLngZoom(_initialLocation, 14.0));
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
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: BtnStyles.primaryBtn(),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              _saveLocation(context);
                            }
                          },
                          icon: const Icon(Icons.save), // Icon for Save button
                          label: Text(translate("Enregistrer")),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: BtnStyles.btnDanger(),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return DeleteConfirmationDialog(
                                  title: translate("Confirmer la suppression"),
                                  confirmationText: translate(
                                      "Êtes-vous sûr(e) de vouloir supprimer cet élément ?"),
                                  onConfirm: () async {
                                    await destroySavedLocation(
                                        widget.place.id, context);
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pop();
                                  },
                                  onCancel: () {
                                    // Handle cancel action
                                    Navigator.of(context).pop();
                                  },
                                );
                              },
                            );
                          },
                          icon: const Icon(
                              Icons.delete), // Icon for Delete button
                          label: Text(translate('Supprimer')),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ],
              ),
            ),
          )),
    );
  }

  void _saveLocation(BuildContext context) async {
    final label = _placeNumberController.text;
    final address = _address;
    final coordinates = json.encode({
      'lat': _initialLocation.latitude,
      'lon': _initialLocation.longitude,
    });

    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    print(coordinates);
    final url = Uri.parse('$apiurl/localisation_saved/updated');
    final response = await http.post(
      url,
      body: json.encode({
        'label': label,
        'address': address,
        'coordinats': coordinates,
        // 'user_id': userId,
        'id': widget.place.id
      }),
      headers: {
        'Content-Type': 'application/json',
      },
    );
    print(json.encode({
      'label': label,
      'address': address,
      'coordinats': coordinates,
      'id': widget.place.id
    }));
    print(response.body);
    if (response.statusCode == 200) {
      final snackBar = SnackBar(
        /// need to set following properties for best effect of awesome_snackbar_content
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        content: AwesomeSnackbarContent(
          title: 'Location updated',
          message:
              'This is an example error message that will be shown in the body of snackbar!',

          /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
          contentType: ContentType.success,
        ),
      );

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(snackBar);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
      );
    } else {
      // Handle error
      print('Failed to save location: ${response.reasonPhrase}');
    }
  }

  Future<void> destroySavedLocation(int id, BuildContext context) async {
    final url = Uri.parse('$apiurl/localisation_saved/destroy');

    try {
      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'id': id,
        }),
      );

      if (response.statusCode == 200) {
        final snackBar = SnackBar(
          /// need to set following properties for best effect of awesome_snackbar_content
          elevation: 0,
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          content: AwesomeSnackbarContent(
            title: "Bien supprimé !",
            message:
                'La suppression de votre localisation enregistrée a été effectuée avec succès.',

            /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants
            contentType: ContentType.success,
          ),
        );

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(snackBar);
      } else {
        throw Exception(
            'Failed to destroy location. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error destroying location: $e');
    }
  }
}

class DeleteConfirmationDialog extends StatelessWidget {
  final String title;
  final String confirmationText;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const DeleteConfirmationDialog({
    super.key,
    required this.title,
    required this.confirmationText,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 10,
            ),
            Column(
              children: [
                Image.asset(
                  'assets/images/icons/oiu].png',
                  width: 100,
                ),
                const SizedBox(height: 8), // Add space between image and title
                Padding(
                  padding:
                      const EdgeInsets.all(8.0), // Adjust the padding as needed
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(confirmationText),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: onCancel,
                  child: const Text(
                    'Annuler',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onConfirm,
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Confirmer',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
