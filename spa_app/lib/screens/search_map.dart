import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_app/Models/Drawer.dart';
import 'package:http/http.dart' as http;
import 'package:spa_app/page_transltion/drawer_tr.dart';
import 'package:spa_app/page_transltion/home_tr.dart';
import 'package:spa_app/screens/Details.dart';
import 'package:spa_app/screens/Details_salon.dart';
import 'package:permission_handler/permission_handler.dart';

class MyMap extends StatefulWidget {
  @override
  _MyMapState createState() => _MyMapState();
}

class _MyMapState extends State<MyMap> {
  final TextEditingController _controller = TextEditingController();

  final Completer<GoogleMapController> _controllerSSS = Completer();
  final Set<Marker> markers = <Marker>{};
  bool isListVisible = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String? currentCity;
  List<PlaceOption> filteredList = [];
  Position? P;
  Future<void> getCurrentCity() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        setState(() {
          currentCity = placemarks[0].locality;
        });
      } else {
        setState(() {
          currentCity = 'City not found';
        });
      }
    } catch (e) {
      print(e);
      setState(() {
        currentCity = 'Error getting location';
      });
    }
    print(currentCity.toString() +
        "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa");
  }

  fetchdata() async {
    list = await fetchPlaces();
    getUserLocation();

    filteredList = list;
    setState(() {});
  }

  List<PlaceOption> list = [];
  Future<List<PlaceOption>> fetchPlaces() async {
    // await getCurrentCity();
    final response = await http.post(
      Uri.parse('https://app.spabooking.pro/api/getSalonsFromMaps'),
      body: {"city": "Tanger"},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> salonList = data['salons'];

      return salonList.map((salonJson) {
        String imageUrl = '';
        final Map<String, dynamic> addressMap = salonJson['address_map'] != null
            ? json.decode(salonJson['address_map'])
            : <String, dynamic>{};

        if (salonJson['media'] != null &&
            salonJson['media'].isNotEmpty &&
            salonJson['media'][0]['original_url'] != null) {
          imageUrl = salonJson['media'][0]['original_url'];
        } else {
          imageUrl =
              "https://www.lifewire.com/thmb/5Y8ggTdQiyLdq9us-IMpsACJP-s=/1500x0/filters:no_upscale():max_bytes(150000):strip_icc()/alert-icon-5807a14f5f9b5805c2aa679c.PNG";
        }
        if (addressMap['lat'] != null && addressMap['lon'] != null) {
          addMarker(
              LatLng(double.parse(addressMap['lat']),
                  double.parse(addressMap['lon'])),
              salonJson['name']);
        }

        return PlaceOption(
          latitude: double.parse(
              addressMap['lat'].toString() == 'null' ? "0" : addressMap['lat']),
          longitude: double.parse(
              addressMap['lon'].toString() == 'null' ? "0" : addressMap['lon']),
          placeName: salonJson['name'],
          placeCity: salonJson['city'],
          placeRating: salonJson['reviews']['average_rating'].toString(),
          placeImage:
              imageUrl, // Provide a placeholder image path or any default image
          isFemalePlace:
              salonJson['genre'].contains('Femme') ? 'female' : 'male',
          isOpen: salonJson['available'] == '1', id: salonJson['id'].toString(),
        );
      }).toList();
    } else {
      throw Exception(
          'sssssssssssssssssssssssssssssssssssssssssssssssssss Failed to load places');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();

    fetchdata();
  }

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(String key, Map<String, String> translationMap) {
    return translationMap[key] ?? key;
  }

  void getUserLocation() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      // Permission granted, proceed to get location
      try {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        setState(() {
          P = position;
        });
      } catch (e) {
        print("Error getting location: $e");
      }
    } else {
      // Permission denied, handle accordingly
      print("Location permission denied");
    }
    print("i tryed ::::::::::::::::" + P.toString());

    if (P != null) {
      GoogleMapController controller = await _controllerSSS.future;

      // Get the center of the bounds
      LatLng center = LatLng(
        P!.latitude,
        P!.longitude,
      );

      // Set different zoom levels based on whether it's a region or a province
      double zoomLevel = 10;

      print("i tryed ::::::::::::::::");
      controller.moveCamera(CameraUpdate.newLatLngZoom(center, zoomLevel));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: const Color(0xFFD91B5B),
        elevation: 0,
        title: Center(
          child: Text(
            selectedLanguage == "English"
                ? translate('Tout les salon', home_English)
                : selectedLanguage == "Arabic"
                    ? translate('Tout les salon', home_Arabic)
                    : 'Tout les salon',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
              shadows: [
                Shadow(
                  color: Colors.grey.withOpacity(0.5),
                  blurRadius: 2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MyMap()),
              );
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawer(
          currentPage: selectedLanguage == "English"
              ? translate('Explore salon', drawer_English)
              : selectedLanguage == "Arabic"
                  ? translate('Explore salon', drawer_Arabic)
                  : 'Explore salon'),
      body: Column(
        children: [
          Expanded(
            child: GoogleMap(
              onMapCreated: (GoogleMapController controller) =>
                  _controllerSSS.complete(controller),
              initialCameraPosition: P != null
                  ? CameraPosition(
                      target: LatLng(
                        P!.latitude,
                        P!.longitude,
                      ),
                      zoom: 10,
                    )
                  : const CameraPosition(
                      target: LatLng(35.262956, -5.561728),
                      zoom: 8,
                    ),
              markers: markers,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: (query) {
                      filterList(query);
                    },
                    decoration: InputDecoration(
                      hintText: selectedLanguage == "English"
                          ? translate('Rechercher des salons...', home_English)
                          : selectedLanguage == "Arabic"
                              ? translate(
                                  'Rechercher des salons...', home_Arabic)
                              : 'Rechercher des salons...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    filterList(_controller.text);
                  },
                  child: Text(selectedLanguage == "English"
                      ? translate('Rechercher', home_English)
                      : selectedLanguage == "Arabic"
                          ? translate('Rechercher', home_Arabic)
                          : 'Rechercher'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    setState(() {
                      isListVisible = !isListVisible;
                    });
                  },
                  icon: Icon(
                      !isListVisible ? Icons.visibility_off : Icons.visibility,
                      color: !isListVisible
                          ? Colors.grey
                          : const Color(0xFFD91B5B)),
                ),
              ],
            ),
          ),
          AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              height: isListVisible ? null : 0,
              child: Visibility(
                  visible: isListVisible,
                  child: Expanded(
                    child: Visibility(
                      visible: isListVisible,
                      child: ListView.builder(
                        scrollDirection: Axis.vertical,
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          return filteredList[index];
                        },
                      ),
                    ),
                  ))),
        ],
      ),
    );
  }

  void addMarker(LatLng position, String placeName) {
    final marker = Marker(
      markerId: MarkerId(placeName),
      position: position,
      infoWindow: InfoWindow(
        title: placeName,
      ),
    );
    markers.add(marker);
  }

  void filterList(String query) {
    setState(() {
      filteredList = list
          .where((place) =>
              place.placeName.toLowerCase().contains(query.toLowerCase()) ||
              place.placeCity.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }
}

class PlaceOption extends StatelessWidget {
  final String placeName;
  final String placeCity;
  final String placeRating;
  final String placeImage;
  final String
      isFemalePlace; // Add a boolean to determine if it's a female place
  final bool isOpen;
  final double latitude;
  final double longitude;
  final String id;

  const PlaceOption({
    required this.placeName,
    required this.placeCity,
    required this.placeRating,
    required this.placeImage,
    required this.isFemalePlace,
    required this.isOpen,
    required this.latitude,
    required this.longitude,
    required this.id,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => SalonDetails(
                    id: id,
                  )),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: NetworkImage(placeImage),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        placeName,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                        overflow:
                            TextOverflow.ellipsis, // Truncate with ellipsis
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        placeCity,
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey),
                        overflow:
                            TextOverflow.ellipsis, // Truncate with ellipsis
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Color(0xFFD91B5B)),
                          const SizedBox(width: 4),
                          Text(
                            placeRating,
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFFD91B5B)),
                            overflow:
                                TextOverflow.ellipsis, // Truncate with ellipsis
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                    width: 8), // Add some spacing between the text and icons
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(
                            isFemalePlace == "female"
                                ? Icons.female
                                : Icons.male,
                            color: Colors.pink),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 60,
                          child: Text(
                            isFemalePlace,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.pink),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          isOpen ? Icons.check_circle : Icons.cancel,
                          color: isOpen ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 4),
                        SizedBox(
                            width: 60,
                            child: Text(
                              isOpen ? 'Open' : 'Closed',
                              style: TextStyle(
                                fontSize: 12,
                                color: isOpen ? Colors.green : Colors.red,
                              ),
                            )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 25,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SalonDetails(
                                      id: id,
                                    )),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 2, // Adjust the elevation as needed
                        ),
                        // You can customize the color, textColor, and child as needed
                        // ...
                        child: Text(
                          'Explorer le salon',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
