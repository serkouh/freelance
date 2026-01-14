import 'dart:async';
import 'dart:convert';

import 'package:chauffeur/backend/handlers/carModel.dart';
import 'package:chauffeur/backend/handlers/reservations.dart';
import 'package:chauffeur/backend/models/adressModel.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:chauffeur/widgets/bottom_select_sheet.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:chauffeur/utils/constants/variables.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ReservationHandler {
  Address? cheffeurpostion;
  Address? Sartingposting;
  Address? Arrivingposting;
  double distance = 0;
  double time = 0;
  int step = 0;
  int radiat = 5;
  List<Car> allcards = [];
  Car? selected_car;
  List<Trip> AllClient = [];
  Trip? SelectedClient;
  String Price = '0';
  String PromotionnalPrice = 'null';
  bool instant = true;
  Reservation? incase;
  String timerest = '0';
  String start_traject = '0';
  bool islive = false;
  double timerStarted = 120;
  int inside = 0;
  List<LatLng> carsAroind = [];
  bool loading = false;
  bool mapshown = false;
  BottomSheetType currentSheet = BottomSheetType.selectCar;
  bool accepted = false;
  void storechofferpostion(String address, double latitude, double longitude) {
    cheffeurpostion = Address(
      address: address,
      latitude: latitude,
      longitude: longitude,
    );
    print('Address depart: $address');
  }

  void princhofferpostion() {
    if (cheffeurpostion != null) {
      print('Address : ${cheffeurpostion!.address}');
      print('Latitude : ${cheffeurpostion!.latitude}');
      print('Longitude : ${cheffeurpostion!.longitude}');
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

  String getchiffeuradress() {
    return getAddressText(cheffeurpostion);
  }

  String getstartadress() {
    return getAddressText(cheffeurpostion);
  }

  Future<String> calculateTravelTime({
    required String apiKey,
    required LatLng origin,
    required LatLng destination,
  }) async {
    final url =
        'https://maps.googleapis.com/maps/api/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['routes'] != null && data['routes'].isNotEmpty) {
        final String travelTime =
            data['routes'][0]['legs'][0]['duration']['text'];

        timerest = travelTime;

        return travelTime;
      } else {
        return "-1";
      }
    } else {
      return "-2";
    }
  }

  changestep(int st, String source) {
    step = st;
    print("Curret Step changed by $source: $step");
  }

  Future<void> GetAllCars() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    try {
      final body = jsonEncode({
        'chauffeur_id': int.parse(userId ?? '0'),
      });

      final response = await http.post(
        Uri.parse("$apiurl/getVehiculesByChauffeurId"),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('Request Body:');
      jsonDecode(body).forEach((key, value) {
        print('$key: $value');
      });

      print('Response Body:');
      print(response.body);

      if (response.statusCode == 200) {
        List cars = jsonDecode(response.body)['Vehicules'];
        allcards = cars.map((item) => Car.fromJson(item)).toList();

        for (var car in allcards) {
          print('matricule: ${car.matricule}');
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

  Future<void> connectAndDisconnectChauffeur() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    final Map<String, dynamic> body = {
      "vehicule_id": selected_car!.id,
      "connect": 1,
      "chauffeur_id": int.parse(userId ?? '0'),
    };

    try {
      final http.Response response = await http.post(
        Uri.parse("$apiurl/connectAndDisconnectChauffeur"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );
      print("***************************************************************");
      print(body);
      print(response.body);

      if (response.statusCode == 200) {
        Map<String, dynamic> json = jsonDecode(response.body);

        List<dynamic> reservations = json["reservations"];

        List<Trip> tripList = [];
        print(reservations.length);
        for (var reservation in reservations) {
          Trip trip =
              Trip.fromJson(reservation, "connectAndDisconnectChauffeur");
          print(trip.status);
          tripList.add(trip);
        }

        AllClient = tripList;
      } else {
        print(response.body);
      }
      print('API call successful');
      changestep(1, "connect and disconnect chauffeur");
    } catch (error) {
      print('Failed to make the API call 3: $error');
    }
  }

  Future<String> fetchReservationstates() async {
    final response = await http.get(
      Uri.parse('$apiurl/getReservationById/${SelectedClient!.id}'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++");
      print(data['Reservation']['status']);
      if (data['Reservation']['status'] == 'annuler') {
        incase = Reservation.fromJson(data['Reservation']);
        return 'A';
      } else if (data['Reservation']['status'] == 'terminer') {
        incase = Reservation.fromJson(data['Reservation']);
        return 'T';
      } else {
        return 'C';
      }
    } else {
      return 'F';
      throw Exception('Failed to load reservations');
    }
  }

/*
  Future<String> fetchReservationstatesSocket() async {
    final channel =
        IOWebSocketChannel.connect('wss://app.mojanah.com/websocket');

    // Listen for messages from the server
    channel.stream.listen((message) async {
      // Parse the received message as needed
      Map<String, dynamic> data = json.decode(message);
      print(data['Reservation']['status']);
      if (data['Reservation']['status'] == 'annuler') {
        incase = Reservation.fromJson(data['Reservation']);
        return 'A';
      } else if (data['Reservation']['status'] == 'terminer') {
        incase = Reservation.fromJson(data['Reservation']);
        return 'T';
      } else {
        return 'C';
      }
    });
  }
*/
  Future<List<Map<String, LatLng>>> fetchallCloseCars() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    final Map<String, dynamic> body = {
      "chauffeur_id": int.parse(userId ?? '0'),
    };

    try {
      final http.Response response = await http.post(
        Uri.parse("$apiurl/connectScanChauffeur"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> json = jsonDecode(response.body);
        List<Map<String, LatLng>> carLocationList = [];

        if (json.containsKey('chauffeurs')) {
          List<dynamic> vehicules = json['chauffeurs'];

          for (var vehicule in vehicules) {
            if (vehicule.containsKey('user')) {
              String carId =
                  vehicule['category_id'].toString(); // Extract car ID
              var chauffeur = vehicule['user'];

              if (chauffeur.containsKey('location')) {
                // Extract latitude and longitude values
                Map<String, dynamic> location =
                    jsonDecode(chauffeur['location']);
                double lat = double.parse(location['lat'].toString());
                double lng = double.parse(location['long'].toString());

                // Store in the map with car ID as the key and LatLng as the value
                Map<String, LatLng> carLocationMap = {carId: LatLng(lat, lng)};
                carLocationList.add(carLocationMap);
              }
            }
          }
        }

        print(
            "*************************************************************1111111111${carLocationList.length}");
        return carLocationList;
      } else {
        print(response.body);
      }
      print('API call successful');
      changestep(1, "fetchclose cars");
      return [];
    } catch (error) {
      print('Failed to make the API call 1: $error');
      return [];
    }
  }

  Future<void> EndReservation() async {
    Map<String, dynamic> requestBody = {
      "reservation_id": SelectedClient?.id,
    };

    // Encode the request body
    String encodedBody = json.encode(requestBody);

    final response = await http.post(
      Uri.parse('$apiurl/reservationTerminer'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // Add any additional headers if required
      },
      body: encodedBody,
    );
    if (response.statusCode == 200) {
      SelectedClient = null;
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<void> StartTraject() async {
    Map<String, dynamic> requestBody = {
      "reservation_id": SelectedClient?.id,
    };

    // Encode the request body
    String encodedBody = json.encode(requestBody);

    final response = await http.post(
      Uri.parse('$apiurl/startTraject'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        // Add any additional headers if required
      },
      body: encodedBody,
    );
    print(requestBody);
    print(response.body);
    if (response.statusCode == 200) {
      start_traject = '1';
      StartDriving();
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<String> AcceptRide(LatLng current, BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    Map<String, double>? distanceValue =
        await getDistanceAndDuration(current, context);
    if (distanceValue == null || distanceValue['distance'] == null) {
      return "Google n'a pas réussi à calculer la distance.";
    }
    final Map<String, dynamic> body = {
      'DBCHAC': distanceValue['distance']!.toStringAsFixed(0).trim(),
      "vehicule_id": selected_car!.id,
      "reservation_id": SelectedClient!.id,
      "chauffeur_id": int.parse(userId ?? '0'),
      "future": !instant ? 'true' : 'false',
    };

    try {
      final http.Response response = await http.post(
        Uri.parse("$apiurl/AcceptationReservationParChauffeur"),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(body),
      );
      print("rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr");
      print('Request Body:');
      body.forEach((key, value) {
        print('$key: $value');
      });

      print('Response Body:');
      print(response.body);
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          jsonDecode(response.body)['status'].toString() == 'true') {
        Map<String, dynamic> result = jsonDecode(response.body);
        print('API call successful');
        print("Iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii1");
        print(
            result['Reservation']['chauffeur']['account']['solde'].toString());
        print(
            "fffffffffffffffffffffffffff 10${result['Reservation']['chauffeur']['account']['solde']}");
        prefs.setString('solde2',
            result['Reservation']['chauffeur']['account']['solde'].toString());

        Price = result['Reservation']['price'].toString();
        PromotionnalPrice = result['Reservation']['promotion_price'].toString();
        changestep(2, "accept ride");
        Sartingposting = Address(
          address: SelectedClient!.departPlace,
          latitude: SelectedClient!.departlat,
          longitude: SelectedClient!.departlong,
        );
        Arrivingposting = Address(
          address: SelectedClient!.arrivalPlace,
          latitude: SelectedClient!.arrivlat,
          longitude: SelectedClient!.arrivelong,
        );
        time = double.parse(SelectedClient!.duration);
        distance = double.parse(SelectedClient!.distance);
        accepted = true;
        return '';
      } else {
        return 'Réservation déjà acceptée';
      }
    } catch (error) {
      return error.toString();
    }
  }

  Future<void> annuleReservation(String message) async {
    final apiUrl = Uri.parse('$apiurl/annuleReservation');
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');

    Map<String, dynamic> data = {
      "msg": message,
      "role": "Chauffeur",
      "user_id": userId.toString()
    };

    // Encode the Map to JSON
    String jsonData = jsonEncode(data);
    final body =
        jsonEncode({"id": SelectedClient!.id, "annulation_msg": jsonData});
    print("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa$body");
    try {
      // Make the HTTP POST request
      final response = await http.post(
        apiUrl,
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: body,
      );

      print("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa${response.body}");
      if (response.statusCode == 200) {
        changestep(0, "aanuer reservation");
        print(
            'Reservation with ID ${SelectedClient!.id} has been successfully cancelled.');
        print('Response: ${response.body}');
      } else {
        // Request failed, handle the error
        print(
            'Failed to cancel reservation with ID ${SelectedClient!.id} Status code: ${response.statusCode}');
      }
    } catch (error) {
      // Handle any exceptions that occur during the request
      print('Error cancelling reservation: $error');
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
    reserve.SelectedClient = Trip.fromJson(json, "historique");
    print(reserve.SelectedClient.toString());
    print(
        "rrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrrr");
    reserve.distance = double.parse(reserve.SelectedClient!.distance);
    reserve.Price = json['price'];
    reserve.selected_car = Car.fromJson(json['vehicule']);

    return reserve;
  }

  Future<Map<String, double>?> getDistanceAndDuration(
      LatLng current, BuildContext context) async {
    print("///////////////////////////////////////////////");
    print(current);
    print(SelectedClient!.departlat);
    print(SelectedClient!.departlong);
    try {
      final response = await http.get(
        Uri.parse(
          'https://maps.googleapis.com/maps/api/distancematrix/json?units=metric&origins=${current.latitude},${current.longitude}&destinations=${SelectedClient!.departlat},${SelectedClient!.departlong}&key=$distanceApiKey',
        ),
      );
      print("///////////////////////////////////////////////");
      print(
          'https://maps.googleapis.com/maps/api/distancematrix/json?units=metric&origins=${current.latitude},${current.longitude}&destinations=${SelectedClient!.departlat},${SelectedClient!.departlong}&key=$distanceApiKey');
      /*  Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HtmlResponseView(htmlContent: response.body),
        ),
      );*/
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final distanceText = data['rows'][0]['elements'][0]['distance']['text'];
        double distance;

        if (distanceText.contains('km')) {
          final double distanceInKm =
              double.parse(distanceText.replaceAll(RegExp(r'[^\d.]'), ''));
          distance = distanceInKm;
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

  Future<void> EnterZone() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    Map<String, dynamic> requestBody = {
      "title": "Le chauffeur est à proximité.",
      "type": "EnterZone",
      "message":
          "Le chauffeur est proche, préparez-vous à commencer votre trajet.",
      "user_id": userId.toString(),
    };

    String encodedBody = json.encode(requestBody);

    final response = await http.post(
      Uri.parse('$apiurl/sendNotification'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: encodedBody,
    );

    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<void> StartDriving() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    Map<String, dynamic> requestBody = {
      "title": "Votre course a commencé.",
      "type": "RideStarted",
      "message": "Attachez votre ceinture et profitez de votre trajet.",
      "user_id": userId.toString(),
    };

    String encodedBody = json.encode(requestBody);

    final response = await http.post(
      Uri.parse('$apiurl/sendNotification'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: encodedBody,
    );

    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  Future<void> Cancel_Notif() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString('user_id2');
    Map<String, dynamic> requestBody = {
      "title": "Reservation annuler",
      "type": "Cancel",
      "message": "La reservation a ete annuler par le chaffeur",
      "user_id": userId.toString(),
    };

    String encodedBody = json.encode(requestBody);

    final response = await http.post(
      Uri.parse('$apiurl/sendNotification'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: encodedBody,
    );

    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to load reservations');
    }
  }

  void printData() {
    /*  print('selected: $selected');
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
    print('dateReservation: $dateReservation');*/
  }
  reset() {
    cheffeurpostion = null;
    Sartingposting = null;
    Arrivingposting = null;
    distance = 0;
    time = 0;
    step = 0;
    radiat = 5;
    allcards = [];
    selected_car = null;
    AllClient = [];
    SelectedClient = null;
    Price = '0';
    PromotionnalPrice = 'null';
    instant = true;
    incase = null;
    timerest = '0';
    start_traject = '0';
    islive = false;
    timerStarted = 120;
    inside = 0;
    carsAroind = [];
    loading = false;
    mapshown = false;
    currentSheet = BottomSheetType.selectCar;
    accepted = false;
  }
}
