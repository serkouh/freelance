import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mojanah/backend/handlers/carModel.dart';
import 'package:mojanah/backend/handlers/chauffeurModel.dart';
import 'package:mojanah/backend/handlers/payments.dart';
import 'package:mojanah/backend/handlers/places.dart';
import 'package:mojanah/backend/handlers/reservations.dart';
import 'package:mojanah/backend/models/adressModel.dart';
import 'package:http/http.dart' as http;
import 'package:mojanah/utils/constants/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReservationHandler {
  bool logout = false;
  bool selected = false;
  Address? address_depart;
  bool isnear = false;

  Address? address_arrive;
  LatLng depart = const LatLng(0, 0);
  LatLng arrive = const LatLng(0, 0);
  Address? thirdAdress;
  int passengers = 1;
  List<Car> allcards = [];
  Car? selected_car;
  List<Chauffeur> allchauffeurs = [];
  List<Place> savedLocations = [];
  Place? selectedLocation;
  Chauffeur? selected_chauffeur;
  String methode = '2';
  int step = -1;
  double distance = 0;
  double time = 0;
  String timerest = '0';
  String timetraject = '0';
  String reservation_id = '0';
  String start_traject = '0';
  String referenceNumber = '0';
  bool now = true;
  String dateReservation = DateTime.now().toString().substring(0, 16);
  List<PaymentMethod> paymentsMethodes = [];
  Reservation? incase;
  String cahufURL = '';
  void storeAddressdepart(String address, double latitude, double longitude) {
    address_depart = Address(
      address: address,
      latitude: latitude,
      longitude: longitude,
    );

    print('Address depart: $address');
  }

  void storeAddressarrive(String address, double latitude, double longitude) {
    address_arrive = Address(
      address: address,
      latitude: latitude,
      longitude: longitude,
    );
    print('Address arrive: $address');
  }

  void printAddressarrive() {
    if (address_arrive != null) {
      print('Address : ${address_arrive!.address}');
      print('Latitude : ${address_arrive!.latitude}');
      print('Longitude : ${address_arrive!.longitude}');
    } else {
      print('Address  is null.');
    }
  }

  void printAddressdepart() {
    if (address_depart != null) {
      print("adress depart");
      print('Address : ${address_depart!.address}');
      print('Latitude : ${address_depart!.latitude}');
      print('Longitude : ${address_depart!.longitude}');
    } else {
      print('Address  is null.');
    }
  }

  String getAddressText(Address? address) {
    if (address != null) {
      return address.address;
    } else {
      return 'Address non choisi';
    }
  }

  String getAddressDepartText() {
    return getAddressText(address_depart);
  }

  String getAddressArriveText() {
    return getAddressText(address_arrive);
  }

  Future<Map<String, double>?> getDistanceAndDuration() async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://maps.googleapis.com/maps/api/distancematrix/json?units=metric&origins=${address_depart!.latitude},${address_depart!.longitude}&destinations=${address_arrive!.latitude},${address_arrive!.longitude}&key=$distanceApiKey',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final distanceText = data['rows'][0]['elements'][0]['distance']['text'];
        double distance;

        if (distanceText.contains('km')) {
          final double distanceInKm =
              double.parse(distanceText.replaceAll(RegExp(r'[^\d.]'), ''));
          distance = distanceInKm * 1000;
        } else {
          distance =
              double.parse(distanceText.replaceAll(RegExp(r'[^\d.]'), ''));
        }
        this.distance = distance;
        final durationText = data['rows'][0]['elements'][0]['duration']['text'];
        double duration;

        if (durationText.contains('min')) {
          duration =
              double.parse(durationText.replaceAll(RegExp(r'[^\d.]'), ''));
        } else {
          final double durationInSeconds =
              double.parse(durationText.replaceAll(RegExp(r'[^\d.]'), ''));
          duration = durationInSeconds / 60;
        }
        time = duration;
        timetraject = duration.toStringAsFixed(2);
        print('Distance: $distance meters');
        print('Duration: $duration seconds');

        return {'distance': distance, 'duration': duration};
      } else {
        throw Exception('Failed to fetch distance and duration');
      }
    } catch (e) {
      print("Error: $e");
    }
    return null;
  }

  Future<void> sendDataToBackend() async {
    try {
      Map<String, double>? distance = await getDistanceAndDuration();
      if (distance != null) {
        final prefs = await SharedPreferences.getInstance();
        String? userId = prefs.getString('user_id');

        final body = jsonEncode({
          'client_id': userId,
          'arrival_place': getAddressArriveText(),
          'depart_place': getAddressDepartText(),
          'metre': distance['distance']!.toStringAsFixed(0).trim(),
          'numbre_personnes': passengers,
          "arrival_place_lat_long": jsonEncode({
            'lat': address_arrive!.latitude,
            'long': address_arrive!.longitude,
          }),
          "depart_place_lat_long": jsonEncode({
            'lat': address_depart!.latitude,
            'long': address_depart!.longitude,
          }),
        });

        final response = await http.post(
          Uri.parse("$apiurl/getPriceReservation"),
          headers: {'Content-Type': 'application/json'},
          body: body,
        );

        print('Request Body:');
        jsonDecode(body).forEach((key, value) {
          print('$key: $value');
        });

        print('Response Body:');
        print(response.body);
        /*  jsonDecode(response.body).forEach((key, value) {
        print('$key: $value');
      });*/

        if (response.statusCode == 200) {
          List cars = jsonDecode(response.body)['vehicules_price'];
          allcards = cars
              .map((item) => Car.fromJson(
                    item,
                  ))
              .toList();

          // Print the list of cars
          for (var car in allcards) {
            print(
                'Title: ${car.title}, Price: ${car.priceReservations}, Price: ${car.priceReservations}');
          }

          print('Data sent to backend successfully');
        } else {
          throw Exception('Failed to send data to backend');
        }
      }
    } catch (e) {
      print('Error2: $e');
      return;
    }
  }

  Future<void> GetAvailablePaymetns(String price) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString('user_id');

      final body = jsonEncode({
        'client_id': userId,
        'prix': price,
      });

      final response = await http.post(
        Uri.parse("$apiurl/getPyementModes"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });

      print('Response Body:');
      print(response.body);
      /*  jsonDecode(response.body).forEach((key, value) {
        print('$key: $value');
      });*/

      if (response.statusCode == 200) {
        List cars = jsonDecode(response.body)['paymentModes'];
        paymentsMethodes =
            cars.map((item) => PaymentMethod.fromJson(item)).toList();

        // Print the list of cars
        for (var car in paymentsMethodes) {
          print(
              'Title: ${car.description}, Price: ${car.label}, Price: ${car.id}');
        }

        print('Data sent to backend successfully');
      } else {
        throw Exception('Failed to send data to backend');
      }
    } catch (e) {
      print('Error: $e');
      return;
    }
  }

  changestep(int st) {
    step = st;
  }

  Future<void> setPickUpLocation(
      double? sourceLatitude, double? sourceLongitude, String? name) async {
    String apiKey = distanceApiKey;
    print("salam a ikhwan$sourceLatitude");
    if (step < 2) {
      if (sourceLatitude != null && sourceLongitude != null) {
        final url =
            'https://maps.googleapis.com/maps/api/geocode/json?latlng=$sourceLatitude,$sourceLongitude&key=$apiKey';

        try {
          final response = await http.get(Uri.parse(url));

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data['results'] != null && data['results'].length > 0) {
              var addressComponents = data['results'][0]['address_components'];
              print(data);
              String formattedAddress = data['results'][0]['formatted_address'];

              String city = '';

              String administrativeAreaLevel1 = '';

              for (var component in addressComponents) {
                List<String> types = List<String>.from(component['types']);

                if (types.contains('locality')) {
                  city = component['long_name'];
                } else if (types.contains('administrative_area_level_1')) {
                  administrativeAreaLevel1 = component['long_name'];
                }
              }

              String address = await getAddressFromCoordinates(
                  sourceLatitude, sourceLongitude, '');
              print(address);
              if (step == 0 || step == -1) {
                storeAddressdepart(
                  name ?? address,
                  sourceLatitude,
                  sourceLongitude,
                );
              } else if (step == 1) {
                storeAddressarrive(
                  name ?? address,
                  sourceLatitude,
                  sourceLongitude,
                );
              }
            }
          } else {
            throw Exception('Failed to fetch address from Google Maps API');
          }
        } catch (e) {
          print('Error: $e');
        }
      }
    }
  }

  Future<String> setdepartLocation(
      double? sourceLatitude, double? sourceLongitude, String? name) async {
    String apiKey = distanceApiKey;
    print("salam a ikhwan$sourceLatitude");

    if (sourceLatitude != null && sourceLongitude != null) {
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$sourceLatitude,$sourceLongitude&key=$apiKey';

      try {
        final response = await http.get(Uri.parse(url));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['results'] != null && data['results'].length > 0) {
            var addressComponents = data['results'][0]['address_components'];
            print(data);
            String formattedAddress = data['results'][0]['formatted_address'];

            String city = '';

            String administrativeAreaLevel1 = '';

            for (var component in addressComponents) {
              List<String> types = List<String>.from(component['types']);

              if (types.contains('locality')) {
                city = component['long_name'];
              } else if (types.contains('administrative_area_level_1')) {
                administrativeAreaLevel1 = component['long_name'];
              }
            }

            String address = await getAddressFromCoordinates(
                sourceLatitude, sourceLongitude, '');
            print(address);

            storeAddressdepart(
              name ?? address,
              sourceLatitude,
              sourceLongitude,
            );

            return address;
          }
        } else {
          throw Exception('Failed to fetch address from Google Maps API');
        }
      } catch (e) {
        print('Error: $e');
        return "Non trouvé";
      }
    }
    return "Non trouvé";
  }

  Future<String> getAddressFromCoordinates(
      double latitude, double longitude, String adr) async {
    String apiKey = distanceApiKey;
    final url =
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$apiKey';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'] != null && data['results'].length > 0) {
          var addressComponents = data['results'][0]['address_components'];
          String formattedAddress = data['results'][0]['formatted_address'];

          // Combine all address components up to the city name
          List<String> components = [];
          int i = 0;
          for (var component in addressComponents) {
            i++;
            String longName = component['long_name'];
            components.add(longName);
            if (component['types'].contains('locality')) {
              // Stop adding components after reaching the city name
              break;
            }
          }
          components.removeAt(0);
          if (i == 2) {
            components.insert(0, "route sans nom");
          }
          String combinedAddress = components.join(', ');
          combinedAddress += ', $adr'; // Add the existing address at the end
          return combinedAddress;
        }
      } else {
        throw Exception('Failed to fetch address from Google Geocoding API');
      }
    } catch (e) {
      print('Error: $e');
    }
    // Return the original address if there's an error or no data is retrieved
    return adr;
  }

  Future<String> callDemandeClientPourReservation() async {
    if (address_depart == null) {
      print('Error: address_depart is empty.');
      return 'Error: address_depart is empty.';
    }
    if (address_arrive == null) {
      print('Error: address_arrive is empty.');
      return 'Error: address_arrive is empty.';
    }
    if (time == 0) {
      print('Error: time is empty.');
      return 'Error: time is empty.';
    }
    if (distance == 0) {
      print('Error: distance is empty.');
      return 'Error: distance is empty.';
    }
    if (selected_car == null) {
      print('Error: selected_car is empty.');
      return 'Error: selected_car is empty.';
    }
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    String city = prefs.getString('city') ?? '1';
    String nows = now ? "true" : "false";
    final body = jsonEncode({
      "client_id": userId,
      "depart_place": address_depart!.address,
      "arrival_place": address_arrive!.address,
      "duration": time.toString(),
      "distance": distance.toString(),
      "price": selected_car!.priceReservations,
      "category_vehicule_id": selected_car!.id,
      "payement_mode_id": methode,
      "now": nows,
      "city_id": city,
      "promotion": (selected_car!.PriceSmall == 'null' ||
              selected_car!.PriceSmall == '0')
          ? 0
          : 1,
      "promotion_price": selected_car!.PriceSmall,
      'numbre_personnes': passengers,
      "arrival_Lat_lon": jsonEncode({
        'lat': address_arrive!.latitude,
        'long': address_arrive!.longitude,
      }),
      "depart_lat_lon": jsonEncode({
        'lat': address_depart!.latitude,
        'long': address_depart!.longitude,
      }),
      "depart_date": dateReservation,
      "arrival_date": dateReservation
    });

    print('Request body 5 : $body');

    final apiUrl = Uri.parse('$apiurl/demandeClientPourReservation');

    try {
      final response = await http.post(
        apiUrl,
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: body,
      );
      print(
          "wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww");
      print('Response: ${response.body}');
      //print('body: ${response.body}');
      if (response.statusCode == 200) {
        Map<String, dynamic> parsedResponse = jsonDecode(response.body);
        /*  parsedResponse.forEach((key, value) {
          print('$key: $value');
        });
*/
        reservation_id = parsedResponse['Reservation']['id'].toString();
        referenceNumber =
            parsedResponse['Reservation']['reference_number'].toString();
        print('Request successful!');
        print('Response: ${response.body}');
        print(reservation_id);
        return "";
      } else {
        print('Failed to make API call: ${response.statusCode}');
        return response.body;
      }
    } catch (error) {
      print('Error making API call: $error');
      return error.toString();
    }
  }

  Future<void> annuleReservation(String message) async {
    final apiUrl = Uri.parse('$apiurl/annuleReservation');
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');

    Map<String, dynamic> data = {
      "msg": message,
      "role": "Client",
      "user_id": userId.toString()
    };

    String jsonData = jsonEncode(data);
    final body = jsonEncode({"id": reservation_id, "annulation_msg": jsonData});

    try {
      final response = await http.post(
        apiUrl,
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        step = 0;
        print(
            'Reservation with ID $reservation_id has been successfully cancelled.');
        print('Response: ${response.body}');
      } else {
        print(
            'Failed to cancel reservation with ID $reservation_id. Status code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error cancelling reservation: $error');
    }
  }

  Future<void> terminerReservation() async {
    final apiUrl = Uri.parse('$apiurl/reservationTerminer');

    final body = jsonEncode({
      "id": reservation_id,
    });

    try {
      // Make the HTTP POST request
      final response = await http.post(
        apiUrl,
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: body,
      );

      // Check if the request was successful
      if (response.statusCode == 200) {
        step = 3;
        print(
            'Reservation with ID $reservation_id has been successfully cancelled.');
        print('Response: ${response.body}');
      } else {
        print(
            'Failed to cancel reservation with ID $reservation_id. Status code: ${response.statusCode}');
      }
    } catch (error) {
      // Handle any exceptions that occur during the request
      print('Error cancelling reservation: $error');
    }
  }

  Future<void> fetchReservations() async {
    print("////////////////////////////////////////////");
    print(reservation_id);
    Map<String, dynamic> requestBody = {
      "reservation_id": reservation_id,
    };

    // Encode the request body
    String encodedBody = json.encode(requestBody);

    final response = await http.post(
      Uri.parse('$apiurl/reservationAccepted'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // Add any additional headers if required
      },
      body: encodedBody,
    );
    print(response.body);
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      print(reservation_id);
      final List<dynamic> reservationList = data['reservation'];
      print(reservationList);
      if (reservationList.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();

        prefs.setString(
            'solde', reservationList[0]['user']['account']['solde'].toString());
        timetraject = reservationList[0]['duration'];
      }
      allchauffeurs = reservationList
          .where(
              (item) => item['chauffeur'] != null && item['vehicule'] != null)
          .map((item) => Chauffeur.fromJson(
              item['chauffeur'], item['vehicule'], "reservationAccepted"))
          .toList();
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<String> fetchReservationstates() async {
    print("////////////////////////////////////////////");
    print(reservation_id);
    final response = await http.get(
      Uri.parse('$apiurl/getReservationById/$reservation_id'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      print(data['Reservation']['status']);
      if (data['Reservation']['status'] == 'annuler') {
        incase = Reservation.fromJson(data['Reservation']);
        if (incase != null) {
          print(
              "rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr 1");
          cahufURL = incase!.chauffeur.Image;
          final prefs = await SharedPreferences.getInstance();

          prefs.setString('solde',
              data['Reservation']['user']['account']['solde'].toString());
        }
        return 'A';
      } else if (data['Reservation']['status'] == 'terminer') {
        incase = Reservation.fromJson(data['Reservation']);
        if (incase != null) {
          print(
              "rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr 2 ");
          cahufURL = incase!.chauffeur.Image;
        }
        return 'T';
      } else {
        return 'C';
      }
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<LatLng> GetCurrentDriver() async {
    print("////////////////////////////////////////////++++");
    print(reservation_id);
    final response = await http.get(
      Uri.parse('$apiurl/getReservationById/$reservation_id'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      print(data['Reservation']);
      final Map<String, dynamic> locationData =
          jsonDecode(data['Reservation']['chauffeur']['location'] ?? '{}');
      final double latitude = double.tryParse(locationData['lat'] ?? '0') ?? 0;
      final double longitude =
          double.tryParse(locationData['long'] ?? '0') ?? 0;
      print("////////////////////////////////////////////++++");
      return LatLng(latitude, longitude);
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<List<Map<String, dynamic>>> GetPlaces() async {
    final response = await http.get(
      Uri.parse('$apiurl/predefined_zone'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> predefinedZones = data['Predefined_zone'];
      final List<Map<String, dynamic>> placesList = [];

      for (var zone in predefinedZones) {
        final Map<String, dynamic> locationData =
            jsonDecode(zone['location'] ?? '{}');
        final double latitude =
            double.tryParse(locationData['lat'] ?? '0') ?? 0;
        final double longitude =
            double.tryParse(locationData['long'] ?? '0') ?? 0;

        // Constructing a map for each place
        final Map<String, dynamic> placeMap = {
          'name': zone['depart'],
          'location': LatLng(latitude, longitude),
          "zone": zone['radiation']
        };

        placesList.add(placeMap);
      }
      print("kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk${placesList.length}");
      return placesList;
    } else {
      throw Exception('Failed to load predefined zones');
    }
  }

  Future<void> EndReservation() async {
    Map<String, dynamic> requestBody = {
      "reservation_id": reservation_id,
    };

    // Encode the request body
    String encodedBody = json.encode(requestBody);
    print("aaaaaaab");
    final response = await http.post(
      Uri.parse('$apiurl/reservationTerminer'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: encodedBody,
    );
    print(response.statusCode);
    print(response.body);
    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<void> submitReview(double rate, String content) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    Map<String, dynamic> requestBody = {
      "rate": rate.toString(),
      "content": content,
      "user_id": userId,
      "chauffeur_id": allchauffeurs[0].id.toString(),
    };

    // Encode the request body
    String encodedBody = json.encode(requestBody);

    final response = await http.post(
      Uri.parse('$apiurl/storeReviewChauffeur'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // Add any additional headers if required
      },
      body: encodedBody,
    );
    print(response.body);
    if (response.statusCode == 200) {
      // Handle successful response if needed
    } else {
      throw Exception('Failed to submit review');
    }
  }

  String getMethode() {
    if (methode == '1') {
      return 'Carte bancaire';
    } else if (methode == '2') {
      return 'Solde Mo Jannah';
    }
    return 'Espèces (Cash)';
  }

  Future<String> calculateTravelTime({
    required String apiKey,
    required LatLng origin,
    required LatLng destination,
  }) async {
    print("////////////////////////////////////////");
    print(origin.latitude);
    print(origin.longitude);
    print(destination.latitude);
    print(destination.longitude);
    final url =
        'https://maps.googleapis.com/maps/api/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['routes'] != null && data['routes'].isNotEmpty) {
        final String travelTime =
            data['routes'][0]['legs'][0]['duration']['text'];

        timerest = travelTime;
        print(
            "----------------------------|||||||||||||||||||||||||||||||--------------------------");
        print(timerest);
        return travelTime;
      } else {
        throw Exception('No routes found');
      }
    } else {
      throw Exception('Failed to fetch data from Google Maps API');
    }
  }

  Future<void> fetchSavedLocations(Place place) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id');
    final url = Uri.parse('$apiurl/localisation_saved/$userId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['Saved_location'];

      savedLocations =
          data.map((placeJson) => Place.fromJson(placeJson)).toList();
      savedLocations.add(place);
    } else {
      throw Exception('Failed to load saved locations');
    }
  }

  fromJson(Map<String, dynamic>? json, ReservationHandler reserve) {
    if (json == null ||
        (json['status'] != "en attend" && json['status'] != "en cours")) {
      return reserve;
    }
    String departLatLon = json['depart_lat_lon'] ?? "error here 1";
    String arriveLatLon = json['arrival_Lat_lon'] ?? "error here 2";

    Map<String, dynamic> departLatLonMap = jsonDecode(departLatLon);
    Map<String, dynamic> arriveLatLonMap = jsonDecode(arriveLatLon);
    reserve.reservation_id = json['id'].toString();
    reserve.address_depart = Address(
        latitude: departLatLonMap['lat'] ?? "error here 3",
        longitude: departLatLonMap['long'] ?? "error here 4",
        address: json['depart_place'] ?? "error here 5");
    reserve.depart = LatLng(departLatLonMap['lat'], departLatLonMap['long']);
    reserve.address_arrive = Address(
        latitude: arriveLatLonMap['lat'] ?? "error here 6",
        longitude: arriveLatLonMap['long'] ?? "error here 7",
        address: json['arrival_place'] ?? "error here 8");
    reserve.arrive = LatLng(arriveLatLonMap['lat'], arriveLatLonMap['long']);

    reserve.distance = double.parse(json['distance'] ?? "0");
    reserve.time = double.parse(json['duration'] ?? "0");
    reserve.dateReservation =
        json['depart_date']?.toString().substring(0, 16) ?? "error here 12";
    reserve.methode = json['payement_mode_id']?.toString() ?? "error here 13";
    reserve.passengers = int.parse(json['numbre_personnes'].toString());
    reserve.now = int.parse(json['future'].toString()) == 0;
    reserve.selected_car = Car.fromJson(json['category_vehicule']);

    if (reserve.selected_car != null) {
      reserve.selected_car?.priceReservations = json['promotion'] == 0
          ? json['price'].toString()
          : json['promotion_price'].toString();
    }
    if (json['chauffeur'] != null) {
      reserve.allchauffeurs = [
        Chauffeur.fromJson(
            json['chauffeur'], json['vehicule'], "convert reservation")
      ];
      reserve.allchauffeurs[0] = reserve.allchauffeurs[0];
      print("rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr 3");
      reserve.cahufURL = reserve.allchauffeurs[0].Image;
    }
    reserve.selected = true;
    reserve.timetraject = json['duration'];
    reserve.step = 4;

    return reserve;
  }

  void resetData() {
    selected = false;
    address_depart = null;
    address_arrive = null;
    depart = const LatLng(0, 0);
    arrive = const LatLng(0, 0);
    thirdAdress = null;
    passengers = 1;
    allcards = [];
    selected_car = null;
    allchauffeurs = [];
    savedLocations = [];
    selectedLocation = null;
    selected_chauffeur = null;
    methode = '2';
    step = -1;
    distance = 0;
    time = 0;
    timerest = '0';
    timetraject = '0';
    reservation_id = '0';
    start_traject = '0';
    referenceNumber = '0';
    now = true;
    dateReservation = DateTime.now().toString().substring(0, 16);
    paymentsMethodes = [];
    incase = null;
    cahufURL = '';
  }

  void printData() {
    print(
        "--------------------------------------------------------------------");
    print('selected: $selected');
    print('address_depart: $address_depart');
    print('address_arrive: $address_arrive');
    print('depart: $depart');
    print('arrive: $arrive');
    print('passengers: $passengers');
    print('allcards: $allcards');
    print('selected_car: $selected_car');
    print('allchauffeurs: $allchauffeurs');
    print('savedLocations: $savedLocations');
    print('selectedLocation: $selectedLocation');
    print('selected_chauffeur: $selected_chauffeur');
    print('methode: $methode');
    print('step: $step');
    print('distance: $distance');
    print('time: $time');
    print('timerest: $timerest');
    print('reservation_id: $reservation_id');
    print('now: $now');
    print('dateReservation: $dateReservation');
  }
}
