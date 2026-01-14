import 'package:spabuisiness/Screens/Peaple/staff_class.dart';
import 'package:html/parser.dart' as htmlParser;

class Salon {
  final int id;
  final String name;
  final String address;
  final String description;
  final String phoneNumber;
  final String mobileNumber;
  final String city;
  final String image;
  final int availabilityRange;
  final int available;
  final int accepted;
  final String genre;
  final String createdAt;
  final String updatedAt;
  final String addressMap;
  List<String> AllImages;
  List<StaffMember2> StaffMember2s;
  List<SalonAvailability> availabilitySalon;

  Salon({
    required this.AllImages,
    required this.id,
    required this.name,
    required this.image,
    required this.address,
    required this.description,
    required this.phoneNumber,
    required this.mobileNumber,
    required this.city,
    required this.availabilityRange,
    required this.available,
    required this.accepted,
    required this.genre,
    required this.createdAt,
    required this.updatedAt,
    required this.addressMap,
    required this.StaffMember2s,
    required this.availabilitySalon,
  });

  factory Salon.fromJson(Map<String, dynamic> json) {
    List<dynamic> staffJsonList = json['user_salon'] as List<dynamic>;
    if (staffJsonList.isNotEmpty) {
      staffJsonList.removeAt(0);
    }
    List<StaffMember2> staffMembers = staffJsonList
        .map((staffJson) => StaffMember2.fromJson(staffJson))
        .toList();

    List<String> originalUrls = [];

    List<dynamic> mediaList = json['media'] as List<dynamic>;

    for (var media in mediaList) {
      print(media['original_url']);
      originalUrls.add(media['original_url'] as String);
    }
    if (originalUrls.isEmpty) {
      originalUrls.add("https://spabooking.pro/assets/no-image-18732f44.png");
    }
    String mainImage =
        "https://app.spabooking.pro/storage/" + json['logo'].toString();
    List<SalonAvailability> availability = (json['salon_availability']
            as List<dynamic>)
        .map((availabilityJson) => SalonAvailability.fromJson(availabilityJson))
        .toList();
    print("///////////////////////////////////////");
    print(json['id']);
    print("///////////////////////////////////////");

    return Salon(
      AllImages: originalUrls,
      availabilitySalon: availability,
      image: mainImage,
      id: json['id'],
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      description: stripHtmlTags(json['description'] ?? ''),
      phoneNumber: json['phone_number'] ?? '',
      mobileNumber: json['mobile_number'] ?? '',
      city: json['city'] ?? '',
      availabilityRange: json['availability_range'] ?? '',
      available: json['available'] ?? '',
      accepted: json['accepted'] ?? '',
      genre: json['genre'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      addressMap: json['address_map'] ?? '',
      StaffMember2s: staffMembers,
    );
  }
  factory Salon.defaultSalon() {
    return Salon(
      AllImages: [],
      id: 1,
      name: 'Demo Salon',
      image: 'demo_image_url',
      address: 'Demo Address',
      description: 'Demo Description',
      phoneNumber: '1234567890',
      mobileNumber: '0987654321',
      city: 'Demo City',
      availabilityRange: 0,
      available: 1,
      accepted: 1,
      genre: 'Demo Genre',
      createdAt: '2022-01-01T00:00:00Z',
      updatedAt: '2022-01-01T00:00:00Z',
      addressMap: 'Demo Address Map',
      StaffMember2s: [],
      availabilitySalon: [],
    );
  }
  static String stripHtmlTags(String htmlString) {
    final document = htmlParser.parse(htmlString);
    return document.body!.text;
  }
}
