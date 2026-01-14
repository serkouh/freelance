import 'dart:convert';

class Offer {
  final int id;
  final int idPrestation;
  final String firstName;
  final String lastName;
  final List<String> inclus;
  final String description;
  final String image;
  final double prix;
  final double comission;
  final double latitude;
  final double longitude;
  final int idPrestataire;

  Offer({
    required this.id,
    required this.idPrestation,
    required this.firstName,
    required this.lastName,
    required this.inclus,
    required this.description,
    required this.image,
    required this.prix,
    required this.comission,
    required this.longitude,
    required this.latitude,
    required this.idPrestataire,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    print("mmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmm");
    print(json);
    print("////////////////////////////////////");
    List<dynamic> mediaList = json['prestataire']['media'] as List<dynamic>;

    String avatarUrl =
        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
    for (var media in mediaList) {
      if (media['collection_name'] == 'profile') {
        avatarUrl = media['original_url'];
        break;
      }
    }
    double latitude = 0;
    double longitude = 0;
    if (json['prestataire']['coordinates'] != null) {
      Map<String, dynamic> coordinates =
          jsonDecode(json['prestataire']['coordinates']);
      if (coordinates['latitude'] != null && coordinates['longitude'] != null) {
        if (coordinates['latitude'] != null &&
            coordinates['longitude'] != null) {
          latitude = double.parse(coordinates['latitude']);
          longitude = double.parse(coordinates['longitude']);
        }
      }
    }
    return Offer(
      comission: double.parse(json['comission'].toString()),
      id: json['id'],
      idPrestation: json['prestation_id'],
      firstName: json['prestataire']['firstname'],
      lastName: json['prestataire']['lastname'],
      inclus: json['inclus'] != null
          ? jsonDecode(json['inclus']).cast<String>()
          : [],
      description: json['description'] ?? '',
      prix: double.parse(json['price'].toString()),
      idPrestataire: json['prestataire']['id'],
      image: avatarUrl,
      longitude: longitude,
      latitude: latitude,
    );
  }
}

class ServiceData {
  final String id;
  final String username;
  final String city;
  final String cityAR;
  final String cityEN;
  final String date;
  final String time;
  final String duree;
  final String description;
  final String title;
  final String address;
  final String type;
  List<String> imgs;
  final String specAR;
  final String specEN;
  final String spec;
  final List<Offer> offers;

  ServiceData({
    required this.id,
    required this.username,
    required this.city,
    required this.cityAR,
    required this.cityEN,
    required this.date,
    required this.time,
    required this.duree,
    required this.description,
    required this.title,
    required this.address,
    required this.type,
    required this.imgs,
    required this.offers,
    required this.specAR,
    required this.specEN,
    required this.spec,
  });
  factory ServiceData.fromJson(Map<String, dynamic> json) {
    List<String> originalUrls = json['media']
        .map<String>((media) => media['original_url'].toString())
        .toList()
        .cast<String>(); // Change here

    List<Offer> offers = json['candidatures'] != []
        ? json['candidatures']
            .map<Offer>((offerJson) => Offer.fromJson(offerJson))
            .toList()
            .cast<Offer>()
        : [];
    for (Offer s in offers) {
      print(s.id.toString() + " RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR");
    }
    if (originalUrls.isEmpty) {
      originalUrls.add("https://aircub.ma/assets/no-image-pHRFWSog.png");
    }
    return ServiceData(
      id: json['id'].toString(),
      username: json['client_id'].toString(),
      city:
          json['ville'] != null && json['ville']['label_fr'].toString() != null
              ? json['ville']['label_fr'].toString().toString()
              : 'N/A',
      cityAR:
          json['ville'] != null && json['ville']['label_ar'].toString() != null
              ? json['ville']['label_ar'].toString().toString()
              : 'N/A',
      cityEN:
          json['ville'] != null && json['ville']['label_en'].toString() != null
              ? json['ville']['label_en'].toString().toString()
              : 'N/A',
      date: json['date'],
      time: json['hour'],
      duree: json['nbr'].toString(),
      description: json['description'] ?? '',
      title: json['title'],
      address: json['adresse'],
      type: json['tel'],
      spec: json['categorie'] != null &&
              json['categorie']['label_fr'].toString() != null
          ? json['categorie']['label_fr'].toString().toString()
          : 'N/A',
      specAR: json['categorie'] != null &&
              json['categorie']['label_ar'].toString() != null
          ? json['categorie']['label_ar'].toString().toString()
          : 'N/A',
      specEN: json['categorie'] != null &&
              json['categorie']['label_en'].toString() != null
          ? json['categorie']['label_en'].toString().toString()
          : 'N/A',
      imgs: originalUrls,
      offers: offers,
    );
  }
}
