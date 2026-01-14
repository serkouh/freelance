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
  final String Image;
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
    required this.Image,
    required this.matricule,
    required this.lontitude,
    required this.latitude,
  });
  factory Chauffeur.fromJson(
      Map<String, dynamic>? json, Map<String, dynamic>? vecule, String source) {
    final Map<String, dynamic> locationData =
        jsonDecode(json?['location'] ?? '{}');
    final double latitude = double.tryParse(locationData['lat'] ?? '0') ?? 0;
    final double longitude = double.tryParse(locationData['long'] ?? '0') ?? 0;
    List<dynamic> mediaList = json?['media'] ?? [];
    String avatarUrl =
        "https://i.pinimg1.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";
    print(
        "iiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii$mediaList $source");
    for (var media in mediaList) {
      print(media['original_url']);
      if (media['collection_name'] == 'photo' ||
          media['collection_name'] == 'image') {
        avatarUrl = media['original_url'];
        break;
      }
    }

    return Chauffeur(
      Image: avatarUrl,
      Color: vecule?['color'] ?? '',
      carType: vecule?['constractor_name'] ?? '',
      matricule: vecule?['matricule'] ?? '',
      model: vecule?['model'] ?? '',
      id: json?['id'] ?? 0,
      phoneNumber: json?['phone_number'] ?? '',
      email: json?['email'] ?? '',
      firstName: json?['username'] ?? '',
      lastName: '',
      lontitude: longitude,
      latitude: latitude,
    );
  }
  void printDetails() {
    print('Chauffeur Details:');
    print('ID: $id');
    print('Phone Number: $phoneNumber');
    print('Email: $email');
    print('First Name: $firstName');
    print('Last Name: $lastName');
    print('Car Type: $carType');
    print('Model: $model');
    print('Color: $Color');
    print('Matricule: $matricule');
    print('Longitude: $lontitude');
    print('Latitude: $latitude');
  }
}
