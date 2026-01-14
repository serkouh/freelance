import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mojanah/backend/handlers/Reservation_handler.dart';
import 'package:mojanah/backend/handlers/carModel.dart';
import 'package:mojanah/backend/handlers/chauffeurModel.dart';
import 'package:mojanah/backend/models/adressModel.dart';

class Reservation {
  int id;
  String referenceNumber;
  String departPlace;
  String arrivalPlace;
  String arrivalDate;
  String departDate;
  double price;
  String SubPrice;
  String status;
  Chauffeur chauffeur;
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
  String Annulation;
  Car? selected_car;
  int passengers = 1;
  String start_traject;

  Reservation({
    required this.SubPrice,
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
    required this.selected_car,
    required this.start_traject,
    //  required this.image,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> departLatLon = jsonDecode(json['depart_lat_lon']);
    Map<String, dynamic> arrivalLatLon = jsonDecode(json['arrival_Lat_lon']);
    return Reservation(
      start_traject: json['start_traject'].toString(),
      SubPrice:
          json['promotion'] == 1 ? json['promotion_price'].toString() : '0',
      Annulation: (json['annulation_msg'] ?? '').toString(),
      id: json['id'],
      referenceNumber: json['reference_number'],
      departPlace: json['depart_place'],
      arrivalPlace: json['arrival_place'],
      arrivalDate: json['arrival_date'],
      departDate: json['depart_date'],
      price: double.parse(json['price']),
      status: json['status'],
      chauffeurId: json['chauffeur']?['username'] ?? "Reservation Non accepter",
      chauffeur: Chauffeur.fromJson(
          json['chauffeur'], json['vehicule'], "creat simple reservation"),
      vehiculeId: json['vehicule']?['constractor_name'] ?? "Sans chaffeur",
      categoryId: json['vehicule']?['matricule'] ?? "Reservation Non accepter",
      matricule: json['vehicule']?['matricule'] ?? "Reservation Non accepter",
      joined: json['chauffeur']?['created_at'].toString().substring(0, 5) ??
          "Reservation Non accepter",
      arrivlat: arrivalLatLon['lat'],
      arrivelong: arrivalLatLon['long'],
      payement: json['payement_mode_id'].toString(),
      departlat: departLatLon['lat'],
      departlong: departLatLon['long'],
      distance: double.parse(json['distance'] ?? '0'),
      duration: double.parse(json['duration'] ?? '0'),
      passengers: int.parse(json['numbre_personnes']),
      selected_car: json['vehicule'] != null
          ? Car.fromJson(json['vehicule']['category'])
          : null,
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

    handler.selected = false;
    handler.address_depart = Address(
        address: departPlace, latitude: departlat, longitude: departlong);
    handler.address_arrive = Address(
        address: arrivalPlace, latitude: arrivlat, longitude: arrivelong);

    handler.depart = LatLng(departlat, departlong);
    handler.arrive = LatLng(arrivlat, arrivelong);
    handler.thirdAdress = null;
    handler.passengers = passengers;
    handler.allcards = [];
    handler.selected_car = selected_car;
    if (handler.selected_car != null) {
      handler.selected_car!.priceReservations =
          (SubPrice == '0' ? price : double.parse(SubPrice)).toStringAsFixed(2);
    }
    handler.allchauffeurs = [chauffeur];
    handler.savedLocations = [];
    handler.selectedLocation = null;
    handler.allchauffeurs[0] = chauffeur;
    handler.allchauffeurs[0].printDetails();
    handler.methode = payement;
    handler.step = 4;
    handler.distance = distance;
    handler.time = duration;
    handler.timerest = duration.toStringAsFixed(0);
    handler.reservation_id = id.toString();
    handler.timetraject = duration.toStringAsFixed(0);
    handler.now = true;
    handler.dateReservation = DateTime.now().toString().substring(0, 10);
    handler.reservation_id = id.toString();
    handler.cahufURL = chauffeur.Image;
    handler.start_traject = start_traject;
    return handler;
  }
}
