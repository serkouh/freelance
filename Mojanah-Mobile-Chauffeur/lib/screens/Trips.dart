import 'dart:convert';

class Trip {
  final String id;
  final String referenceNumber;
  final String departPlace;
  final String arrivalPlace;
  final String arrivalDate;
  final String departDate;
  final String distance;
  final String duration;
  final String status;
  final String userId;
  final String username;
  final String phone;
  final String price;
  final String NuberPeople;
  final String image;
  final String reduction;
  String payment;
  double arrivlat;
  double arrivelong;
  double departlat;
  double departlong;

  Trip({
    required this.id,
    required this.referenceNumber,
    required this.departPlace,
    required this.arrivalPlace,
    required this.arrivalDate,
    required this.departDate,
    required this.distance,
    required this.duration,
    required this.status,
    required this.userId,
    required this.username,
    required this.arrivlat,
    required this.arrivelong,
    required this.departlat,
    required this.departlong,
    required this.reduction,
    required this.phone,
    required this.price,
    required this.NuberPeople,
    required this.image,
    required this.payment,
  });
  factory Trip.fromJson(Map<String, dynamic> json, String source) {
    Map<String, dynamic> departLatLon = jsonDecode(json['depart_lat_lon']);
    Map<String, dynamic> arrivalLatLon = jsonDecode(json['arrival_Lat_lon']);
    List<dynamic> mediaList = json['user']?['media'] ?? [];
    String avatarUrl =
        "https://i.pinimg.com/736x/c0/27/be/c027bec07c2dc08b9df60921dfd539bd.jpg";
    for (var media in mediaList) {
      if (media['collection_name'] == 'image' ||
          media['collection_name'] == 'photo') {
        avatarUrl = media['original_url'];
        break;
      }
    }
    print(source);
    print("eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee$mediaList");
    print(json);
    return Trip(
      reduction: json['promotion_price'].toString(),
      image: avatarUrl,
      NuberPeople: json['numbre_personnes'].toString(),
      price: json["price"].toString(),
      id: json['id'].toString(),
      referenceNumber: json['reference_number'].toString(),
      departPlace: json['depart_place'].toString(),
      arrivalPlace: json['arrival_place'].toString(),
      arrivalDate: json['arrival_date'].toString(),
      departDate: json['depart_date'].toString(),
      distance: json['distance'].toString(),
      duration: json['duration'].toString(),
      status: json['status'].toString(),
      userId: json['user_id'].toString(),
      phone: json['user']['phone_number'].toString(),
      username: json['user']['username'],
      payment: json['payment_mode']['label'].toString(),
      arrivlat: arrivalLatLon['lat'],
      arrivelong: arrivalLatLon['long'],
      departlat: departLatLon['lat'],
      departlong: departLatLon['long'],
    );
  }

  @override
  String toString() {
    return 'Trip(id: $id, referenceNumber: $referenceNumber, departPlace: $departPlace, '
        'arrivalPlace: $arrivalPlace, arrivalDate: $arrivalDate, departDate: $departDate, '
        'distance: $distance, duration: $duration, status: $status, userId: $userId)';
  }
}
