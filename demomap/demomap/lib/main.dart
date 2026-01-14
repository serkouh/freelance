import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nearby Shops Map',
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: MapPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Shop {
  final String name;
  final String description;
  final LatLng location;

  Shop({required this.name, required this.description, required this.location});
}

class MapPage extends StatefulWidget {
  @override
  _MapPageState createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  LatLng? userLocation;
  List<Shop> shopLocations = [];

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    LatLng currentLocation = LatLng(position.latitude, position.longitude);

    setState(() {
      userLocation = currentLocation;
      shopLocations = _generateNearbyShops(currentLocation, 5, 0.005);
    });
  }

  List<Shop> _generateNearbyShops(LatLng center, int count, double radius) {
    final random = Random();
    List<Shop> shops = [];

    for (int i = 0; i < count; i++) {
      double offsetLat = (random.nextDouble() - 0.5) * radius * 2;
      double offsetLng = (random.nextDouble() - 0.5) * radius * 2;
      LatLng location =
          LatLng(center.latitude + offsetLat, center.longitude + offsetLng);

      shops.add(Shop(
        name: "Shop ${i + 1}",
        description: "Discover great deals and friendly service!",
        location: location,
      ));
    }
    return shops;
  }

  void _showShopDetails(Shop shop) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.35,
        maxChildSize: 0.6,
        minChildSize: 0.25,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 20),
              Icon(Icons.store_mall_directory, color: Colors.teal, size: 45),
              const SizedBox(height: 16),
              Text(
                shop.name,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                shop.description,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: Icon(Icons.navigation_outlined),
                label: Text("Get Directions"),
                onPressed: () {
                  Navigator.pop(context);
                  // Add direction logic here
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Shops'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: userLocation == null
          ? Center(child: CircularProgressIndicator(color: Colors.teal))
          : FlutterMap(
              options: MapOptions(
                initialCenter: userLocation!,
                initialZoom: 15.5,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  // 'https://tiles.stadiamaps.com/tiles/alidade_smooth/{z}/{x}/{y}{r}.png?api_key=f90192d5-92ff-45c5-96c4-9c132157ff8e',
                  userAgentPackageName: 'com.example.demomap',
                  subdomains: ['a', 'b', 'c'],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      width: 70,
                      height: 70,
                      point: userLocation!,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.teal,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.teal.withOpacity(0.6),
                              blurRadius: 10,
                            )
                          ],
                        ),
                        child: Icon(Icons.my_location,
                            color: Colors.white, size: 35),
                      ),
                    ),
                    ...shopLocations.map((shop) => Marker(
                          width: 55,
                          height: 55,
                          point: shop.location,
                          child: GestureDetector(
                            onTap: () => _showShopDetails(shop),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.teal, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: Offset(0, 3),
                                  )
                                ],
                              ),
                              child: Icon(Icons.storefront_rounded,
                                  color: Colors.teal.shade700, size: 28),
                            ),
                          ),
                        )),
                  ],
                ),
              ],
            ),
    );
  }
}
