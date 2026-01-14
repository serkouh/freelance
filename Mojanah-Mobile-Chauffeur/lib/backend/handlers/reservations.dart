import 'dart:convert';

import 'package:chauffeur/backend/handlers/Reservation_handler.dart';
import 'package:chauffeur/backend/handlers/carModel.dart';
import 'package:chauffeur/backend/models/adressModel.dart';
import 'package:chauffeur/screens/Trips.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Reservation {
  int id;
  String referenceNumber;
  String departPlace;
  String arrivalPlace;
  String arrivalDate;
  String departDate;
  double price;
  String status;
  Trip chauffeur;
  String chauffeurId;
  String vehiculeId;
  String payement;
  String categoryId;
  String matricule;
  String joined;
  double arrivlat;
  double arrivelong;
  double departlat;
  double departlong;
  double distance;
  double duration;
  Car selectedcar;
  String Annulation;
  String start_traject;

  int passengers = 1;
  Reservation({
    required this.id,
    required this.referenceNumber,
    required this.departPlace,
    required this.arrivalPlace,
    required this.payement,
    required this.arrivalDate,
    required this.departDate,
    required this.price,
    required this.status,
    required this.chauffeur,
    required this.vehiculeId,
    required this.categoryId,
    required this.matricule,
    required this.joined,
    required this.arrivlat,
    required this.arrivelong,
    required this.departlat,
    required this.departlong,
    required this.chauffeurId,
    required this.distance,
    required this.duration,
    required this.passengers,
    required this.Annulation,
    required this.selectedcar,
    required this.start_traject,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> departLatLon = jsonDecode(json['depart_lat_lon']);
    Map<String, dynamic> arrivalLatLon = jsonDecode(json['arrival_Lat_lon']);

    return Reservation(
      start_traject: json['start_traject'].toString(),
      Annulation: json['annulation_msg'] ?? '',
      id: json['id'],
      referenceNumber: json['reference_number'],
      departPlace: json['depart_place'],
      arrivalPlace: json['arrival_place'],
      arrivalDate: json['arrival_date'],
      departDate: json['depart_date'],
      price: double.parse(json['price']),
      status: json['status'],
      chauffeurId: json['chauffeur']?['username'] ?? "doesn't exist",
      chauffeur: Trip.fromJson(json, "hsitorique 2"),
      vehiculeId: json['vehicule']?['constractor_name'] ?? "doesn't exist",
      categoryId: json['vehicule']?['matricule'] ?? "doesn't exist",
      matricule: json['vehicule']?['matricule'] ?? "doesn't exist",
      joined: json['chauffeur']?['created_at'].toString().substring(0, 5) ??
          "doesn't exist",
      arrivlat: arrivalLatLon['lat'],
      arrivelong: arrivalLatLon['long'],
      departlat: departLatLon['lat'],
      departlong: departLatLon['long'],
      payement: json['payement_mode_id'].toString(),
      selectedcar: Car.fromJson(json['vehicule']),
      distance: double.parse(json['distance'] ?? '0'),
      duration: double.parse(json['duration'] ?? '0'),
      passengers: int.parse(json['numbre_personnes']),
    );
  }
  List<LatLng> getPoints() {
    List<LatLng> points = [
      LatLng(departlat, departlong),
      LatLng(arrivlat, arrivelong),
    ];
    return points;
  }

  ReservationHandler toReservationHandler() {
    ReservationHandler handler = ReservationHandler();

    handler.Sartingposting = Address(
        address: departPlace, latitude: departlat, longitude: departlong);
    handler.Arrivingposting = Address(
        address: arrivalPlace, latitude: arrivlat, longitude: arrivelong);
    handler.Price = price.toString();
    handler.allcards = [selectedcar];
    handler.selected_car = selectedcar;
    handler.AllClient = [];

    handler.SelectedClient = chauffeur;
    handler.step = 4;
    handler.distance = distance;
    handler.time = duration;
    handler.selected_car = selectedcar;
    handler.mapshown = true;
    return handler;
  }

  void printReservationData() {
    print('Reservation ID: $id');
    print('Reference Number: $referenceNumber');
    print('Departure Place: $departPlace');
    print('Arrival Place: $arrivalPlace');
    print('Arrival Date: $arrivalDate');
    print('Departure Date: $departDate');
    print('Price: $price');
    print('Status: $status');
    print('Chauffeur ID: $chauffeurId');
    print(
        'Chauffeur: ${chauffeur.username}'); // Assuming 'name' is a property of the Trip class
    print('Vehicle ID: $vehiculeId');
    print('Category ID: $categoryId');
    print('Matricule: $matricule');
    print('Joined: $joined');
    print('Arrival Latitude: $arrivlat');
    print('Arrival Longitude: $arrivelong');
    print('Departure Latitude: $departlat');
    print('Departure Longitude: $departlong');
    print('Distance: $distance');
    print('Duration: $duration');
    print('Passengers: $passengers');
    print(
        'Selected Car: ${selectedcar.constructorName}'); // Assuming 'modelName' is a property of the Car class
  }
}
