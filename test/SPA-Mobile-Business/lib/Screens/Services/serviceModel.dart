import 'package:spabuisiness/Screens/Peaple/staff_class.dart';

class ServiceModel {
  int id;
  String image;
  String title;
  double price;
  String state;
  bool reservationAuClient;
  bool reservationInSalon;
  bool active;
  String gender;
  String salon;
  String discount_price;
  String description;
  String duration;
  String salonID;
  List<Categories> categories;
  List<StaffMember2> StaffMember2s;

  ServiceModel({
    required this.id,
    required this.image,
    required this.title,
    required this.price,
    required this.state,
    required this.reservationAuClient,
    required this.reservationInSalon,
    required this.active,
    required this.gender,
    required this.salon,
    required this.discount_price,
    required this.description,
    required this.duration,
    required this.salonID,
    required this.categories,
    required this.StaffMember2s,
  });

  factory ServiceModel.fromJson(
      Map<String, dynamic> json, String id, String salonname) {
    List<dynamic> mediaList = json['media'] as List<dynamic>;

    String mainImage = mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';
    String durationString = json['duration'].toString();
    String formattedDuration = durationString;
    if (!durationString.contains("min")) {
      List<String> durationParts = durationString.split(':');
      int hours = int.parse(durationParts[0]);
      int minutes = int.parse(durationParts[1]);
      formattedDuration =
          '${hours.toString().padLeft(2, '0')} h ${minutes.toString().padLeft(2, '0')} min';
    }

    List<dynamic> categoriesData = json['service_categories'] as List<dynamic>;
    List<Categories> categories = categoriesData.map((categoryJson) {
      return Categories.fromJson(categoryJson);
    }).toList();
    print(json['staff_service']);
    List<StaffMember2> staffMembers = (json['staff_service'] as List<dynamic>)
        .map((staffJson) => StaffMember2.fromjsonWithNoAvaialability(staffJson))
        .toList();

    return ServiceModel(
        StaffMember2s: staffMembers,
        categories: categories,
        salonID: id,
        duration: formattedDuration,
        description: json['description'] ?? '',
        id: json['id'] ?? 0,
        image: mainImage,
        title: json['name'] ?? '',
        price: double.tryParse(json['price']) ?? 0.0,
        state: json['accepted'] == 1 ? 'Accepté' : 'Refusé',
        reservationAuClient: json['enable_at_customer_address'] == 1,
        reservationInSalon: json['enable_booking_at_salon'] == 1,
        active: json['available'] == 1,
        gender: json['genre'] ?? '',
        salon: salonname,
        discount_price: json['discount_price'].toString());
  }
  static ServiceModel empty() {
    return ServiceModel(
      id: 0,
      image: '',
      title: '',
      price: 0.0,
      state: '',
      reservationAuClient: false,
      reservationInSalon: false,
      active: false,
      gender: '',
      salon: '',
      discount_price: '',
      description: '',
      duration: '',
      salonID: '',
      categories: [],
      StaffMember2s: [],
    );
  }
}

class Categories {
  final int id;
  final String name;

  Categories({
    required this.id,
    required this.name,
  });

  factory Categories.fromJson(Map<String, dynamic> json) {
    return Categories(
      id: json['category']['id'],
      name: json['category']['name'],
    );
  }
}
