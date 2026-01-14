import 'dart:convert';

import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_app/page_transltion/service_details_tr.dart';
import 'package:spa_app/screens/Details_salon.dart';
import 'package:spa_app/screens/book.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;

class Details extends StatefulWidget {
  String backgroundImageUrl;
  int ID;

  Details({required this.backgroundImageUrl, required this.ID});

  @override
  _DetailsState createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  String email = '';
  String phone = '';
  double latitude = 3;
  double longitude = 3;
  String salon_id = "";
  String adress = '';
  List<Map<String, dynamic>> availabilityData = [];

  String name = '';
  String description = '';
  List<String> images = [];

  Future<void> _fetchAndStoreServiceDetails() async {
    try {
      final response = await http.get(Uri.parse(
          'https://app.spabooking.pro/api/getServiceById/${widget.ID}'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['service'] != null) {
          Map<String, dynamic> serviceData = data['service'];

          setState(() {
            name = serviceData['name'];
            salon_id = serviceData['salon_id'].toString();
            description = extractPlainText(serviceData['description']);

            // Extracting image URLs from the 'media' list
            images = List<String>.from(serviceData['media'].map((item) {
              return item['original_url'];
            }));
            if (images.isNotEmpty) {
              widget.backgroundImageUrl = images[0];
            }
          });

          // Now, you can use the 'name', 'address', 'description', and 'images' as needed.
        } else {
          print('Error: Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
    try {
      final response = await http.get(Uri.parse(
          'https://app.spabooking.pro/api/getServiceByIdMobile/${widget.ID}'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['status'] == true && data['service'] != null) {
          Map<String, dynamic> serviceData = data['service'];

          setState(() {
            availabilityData = List<Map<String, dynamic>>.from(
                serviceData['service_availability'] ?? []);
          });

          // Now, you can use the 'name', 'address', 'description', and 'images' as needed.
        } else {
          print('Error: Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
    try {
      final response = await http
          .post(Uri.parse('https://app.spabooking.pro/api/getSalonsFromMaps'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['status'] == true && data['salons'] != null) {
          List<dynamic> salonList = data['salons'];

          // Find the salon with id = 1
          Map<String, dynamic>? targetSalon;

          for (var salon in salonList) {
            if (salon['id'].toString() == salon_id) {
              targetSalon = salon;
              break;
            }
          }

          if (targetSalon != null) {
            setState(() {
              email = targetSalon!['address'];
              adress = targetSalon['address'];
              phone = targetSalon['phone_number'];
            });

            if (targetSalon['address_map'].toString() != 'null') {
              final Map<String, dynamic> addressMap =
                  json.decode(targetSalon['address_map']);

              latitude = double.parse(addressMap['lat']);
              longitude = double.parse(addressMap['lon']);
            }
          } else {
            print('Error: Salon with id = 1 not found');
          }
        } else {
          print('Error: Invalid response structure');
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    _fetchAndStoreServiceDetails();
  }

  @override
  void dispose() {
    super.dispose();
  }

  late SharedPreferences _prefsss;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefsss = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefsss.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefsss.setString('selectedLanguage', language);
  }

  String translate(String key, Map<String, String> translationMap) {
    return translationMap[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(10), // Adjust the radius value as needed
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.4),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => Book(
                            serviceId: salon_id,
                          )),
                );
              },
              style: ElevatedButton.styleFrom(
                primary: const Color(0xFFD91B5B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.0),
                ),
              ),
              child: Text(
                selectedLanguage == "English"
                    ? translate('Réserver maintenant', service_details_English)
                    : selectedLanguage == "Arabic"
                        ? translate(
                            'Réserver maintenant', service_details_Arabic)
                        : 'Réserver maintenant',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.0,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => SalonDetails(
                            id: salon_id,
                          )),
                );
              },
              style: ElevatedButton.styleFrom(
                primary: const Color.fromARGB(255, 235, 235, 235),
                onPrimary: const Color(0xFFD91B5B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.0),
                ),
              ),
              child: Text(
                selectedLanguage == "English"
                    ? translate('Explorer le salon', service_details_English)
                    : selectedLanguage == "Arabic"
                        ? translate('Explorer le salon', service_details_Arabic)
                        : 'Explorer le salon',
                style: TextStyle(
                  color: Color(0xFFD91B5B),
                  fontSize: 16.0,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Stack(
        children: [
          Positioned(
              top: 0,
              right: 0,
              child: Container(
                  height: MediaQuery.of(context).size.height * 0.3,
                  width: MediaQuery.of(context).size.width,
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Color(0xFFD91B5B),
                        width: 2.0,
                      ),
                    ),
                  ),
                  child: Image.network(
                    widget.backgroundImageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ))),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.25,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                  height: 80,
                  width: MediaQuery.of(context).size.width * 0.8,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15.0),
                      border: Border.all(
                        color: const Color(0xFFD91B5B),
                        width: 2.0,
                      )),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: images.length,
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    itemBuilder: (context, index) {
                      String imageUrl = images[index];
                      return Padding(
                        padding: const EdgeInsets.all(8),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              widget.backgroundImageUrl = imageUrl;
                            });
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10.0),
                            child: Image.network(
                              imageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                // This is called when the image fails to load
                                return const Icon(
                                  Icons
                                      .error_outline, // You can use any error icon you prefer
                                  color: Colors
                                      .red, // Customize the color if needed
                                  size: 30,
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  )),
            ),
          ),
          Positioned(
              top: 40.0,
              left: 10.0,
              child: CircleAvatar(
                backgroundColor: const Color(0xFFD91B5B),
                radius: 20.0,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              )),
          Positioned(
            top: 42.0,
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD91B5B).withOpacity(0.7),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
              top: MediaQuery.of(context).size.height * 0.36,
              child: SingleChildScrollView(
                  child: Column(children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedLanguage == "English"
                            ? translate('Description', service_details_English)
                            : selectedLanguage == "Arabic"
                                ? translate(
                                    'Description', service_details_Arabic)
                                : 'Description',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD91B5B),
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 12.0,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
                /*   Container(
                  margin: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reviews',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD91B5B),
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      // Display reviews and star rating here
                      Row(
                        children: const [
                          Icon(Icons.star,
                              color: Color(0xFFD91B5B), size: 20.0),
                          Icon(Icons.star,
                              color: Color(0xFFD91B5B), size: 20.0),
                          Icon(Icons.star,
                              color: Color(0xFFD91B5B), size: 20.0),
                          Icon(Icons.star,
                              color: Color(0xFFD91B5B), size: 20.0),
                          Icon(Icons.star_border,
                              color: Color(0xFFD91B5B), size: 20.0),
                          SizedBox(width: 8.0),
                          Text(
                            '4.0',
                            style: TextStyle(
                                fontSize: 12.0, color: Color(0xFFD91B5B)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6.0),
                      Text(
                        'A delightful experience! The atmosphere is amazing, and the service is top-notch. Highly recommended!',
                        style:
                            TextStyle(fontSize: 12.0, color: Colors.grey[800]),
                      ),
                      const SizedBox(height: 6.0),
                      // Add more reviews as needed

                      // Display the distance
                      Text(
                        'Distance: 2.0 km',
                        style:
                            TextStyle(fontSize: 12.0, color: Colors.grey[800]),
                      ),
                    ],
                  ),
                ),*/
                // Contact Us Container
                Container(
                  margin: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedLanguage == "English"
                            ? translate(
                                'Contactez-nous', service_details_English)
                            : selectedLanguage == "Arabic"
                                ? translate(
                                    'Contactez-nous', service_details_Arabic)
                                : 'Contactez-nous',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD91B5B),
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      // Email
                      /*   Row(
                        children: [
                          const Icon(Icons.email,
                              size: 20, color: Color(0xFFD91B5B)),
                          const SizedBox(width: 12.0),
                          Text(
                            "can't find the email",
                            style: TextStyle(
                                fontSize: 12.0, color: Colors.grey[800]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12.0),*/
                      // Phone Number
                      Row(
                        children: [
                          const Icon(Icons.phone,
                              size: 20, color: Color(0xFFD91B5B)),
                          const SizedBox(width: 12.0),
                          Text(
                            phone,
                            style: TextStyle(
                                fontSize: 12.0, color: Colors.grey[800]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12.0),
                      // Send a Message
                      Row(
                        children: [
                          const Icon(Icons.message,
                              size: 20, color: Color(0xFFD91B5B)),
                          const SizedBox(width: 12.0),
                          Text(
                            selectedLanguage == "English"
                                ? translate('Envoyer un message',
                                    service_details_English)
                                : selectedLanguage == "Arabic"
                                    ? translate('Envoyer un message',
                                        service_details_Arabic)
                                    : 'Envoyer un message',
                            style: TextStyle(
                                fontSize: 12.0, color: Colors.grey[800]),
                          ),
                          const SizedBox(width: 12.0),
                          const Icon(Icons.send,
                              size: 20, color: Color(0xFFD91B5B)),
                        ],
                      ),
                    ],
                  ),
                ),
                // Availability List Container
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedLanguage == "English"
                            ? translate('Liste de disponibilité',
                                service_details_English)
                            : selectedLanguage == "Arabic"
                                ? translate('Liste de disponibilité',
                                    service_details_Arabic)
                                : 'Liste de disponibilité',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD91B5B),
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      if (availabilityData.isNotEmpty)
                        for (String day in [
                          'Lundi', // Monday
                          'Mardi', // Tuesday
                          'Mercredi', // Wednesday
                          'Jeudi', // Thursday
                          'Vendredi', // Friday
                          'Samedi', // Saturday
                          'Dimanche' // Sunday
                        ]) ...[
                          const SizedBox(height: 12.0),
                          Visibility(
                              visible: generateText(day),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${selectedLanguage == "English" ? translate(day, service_details_English) : selectedLanguage == "Arabic" ? translate(day, service_details_Arabic) : day}:',
                                    style: const TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 8.0),
                                  // Rounded container for hours
                                  buildAvailabilityText(day),
                                ],
                              )),
                        ],
                      if (availabilityData.isEmpty)
                        Row(
                          children: [
                            Icon(
                              Icons.info, size: 16,
                              color: Color(0xFFD91B5B),
                              //  color: Colors.black,
                            ),
                            SizedBox(
                                width: 8.0), // Adjust the spacing as needed
                            Text(
                              'No service available',
                              style: TextStyle(
                                color: Color(0xFFD91B5B),
                                //  color: Colors.black,
                                fontSize: 14.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                    ],
                  ),
                ),

                /*  Container(
                  margin: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Location',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD91B5B),
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      // Google Maps
                      SizedBox(
                        height: 200.0, // Set the height as needed
                        child: GoogleMap(
                          initialCameraPosition: const CameraPosition(
                            target: LatLng(
                                33.5333312, -7.583331), // Example coordinates
                            zoom: 5,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId('your_location_marker'),
                              position: LatLng(
                                  latitude, longitude), // Example coordinates
                              infoWindow: const InfoWindow(
                                title: 'Your Location',
                                snippet: 'This is your location',
                              ),
                            ),
                          },
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      // Address and Direction Icon
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: Color(0xFFD91B5B)),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Text(
                              adress, // Replace with your actual address
                              style: TextStyle(
                                  fontSize: 16.0, color: Colors.grey[800]),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.directions,
                                color: Color(0xFFD91B5B)),
                            onPressed: () {
                              // Handle direction button press
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),*/

                const SizedBox(
                  height: 60,
                )
              ]))),
        ],
      ),
    );
  }

  bool generateText(String day) {
    Map<String, dynamic> L = {};

    var availability = availabilityData.firstWhere(
        (availability) => availability['day'] == day,
        orElse: () => L);

    if (availability != null) {
      String startTime = availability['start_at'];
      String endTime = availability['end_at'];

      return startTime.toString() != "null" ? true : false;
    } else {
      return false;
    }
  }

  Widget buildAvailabilityText(String day) {
    Map<String, dynamic> L = {};

    var availability = availabilityData.firstWhere(
        (availability) => availability['day'] == day,
        orElse: () => L);

    if (availability != null) {
      String startTime = availability['start_at'];
      String endTime = availability['end_at'];

      return Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: const Color(0xFFD91B5B),
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Text(
            startTime.toString() != "null"
                ? '${startTime.toString().substring(0, 5)} - ${endTime.toString().substring(0, 5)}'
                : 'No data available',
            style: const TextStyle(
              fontSize: 12.0,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ));
    } else {
      return const Text(
        'Not Available',
        style: TextStyle(
          fontSize: 12.0,
          color: Colors.black,
        ),
      );
    }
  }

  String extractPlainText(String htmlContent) {
    var document = parse(htmlContent);
    return parse(document.body!.text).documentElement!.text;
  }

  String generateRandomWord() {
    List<String> words = [
      "Lorem",
      "ipsum",
      "dolor",
      "sit",
      "amet",
      "consectetur",
      "adipiscing",
      "elit",
    ];
    final random = Random();
    return words[random.nextInt(words.length)];
  }
}
