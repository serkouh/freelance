import 'dart:convert';

class Chauffeur {
  final int id;
  final String phoneNumber;
  final String email;
  final String firstName;
  final String lastName;
  final String carType;
  final String model;
  final String Color;
  final String matricule;
  final double lontitude;
  final double latitude;

  Chauffeur({
    required this.id,
    required this.phoneNumber,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.carType,
    required this.model,
    required this.Color,
    required this.matricule,
    required this.lontitude,
    required this.latitude,
  });

  factory Chauffeur.fromJson(
      Map<String, dynamic> json, Map<String, dynamic> vecule) {
    final Map<String, dynamic> locationData = jsonDecode(json['location']);
    final double latitude = double.parse(locationData['lat']);
    final double longitude = double.parse(locationData['long']);
    return Chauffeur(
      Color: vecule['color'],
      carType: vecule['constractor_name'],
      matricule: vecule['matricule'],
      model: vecule['model'],
      id: json['id'],
      phoneNumber: json['phone_number'],
      email: json['email'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      lontitude: longitude,
      latitude: latitude,
    );
  }
}
