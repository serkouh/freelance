import 'package:spabuisiness/src/utils/logger.dart';
import 'package:spabuisiness/src/view/screens/Peaple/staff_class.dart';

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
  String? createdAt;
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
    this.createdAt,
    required this.StaffMember2s,
  });

  factory ServiceModel.fromJson(
      Map<String, dynamic> json, String id, String salonname) {
    List<dynamic> mediaList =
        json.keys.contains('media') ? (json['media'] as List<dynamic>) : [];
    print("1");
    String mainImage = mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';
    String durationString = json['duration'].toString();
    String formattedDuration = durationString;
    print("2");

    if (!durationString.contains("min")) {
      // Check if durationString is not empty
      if (durationString.isNotEmpty) {
        List<String> durationParts = durationString.split(':');

        // Check if there are exactly two parts (hours and minutes)
        if (durationParts.length == 2) {
          try {
            int hours = int.parse(durationParts[0]);
            int minutes = int.parse(durationParts[1]);
            formattedDuration =
                '${hours.toString().padLeft(2, '0')} h ${minutes.toString().padLeft(2, '0')} min';
            print("3");
          } catch (e) {
            // Handle parsing errors
            print("Error parsing duration: $e");
            formattedDuration = durationString; // Fallback to original string
          }
        } else {
          // Handle case where duration is not in the expected format
          print("Invalid duration format: $durationString");
          formattedDuration = durationString; // Fallback to original string
        }
      } else {
        print("Duration string is empty.");
        formattedDuration = durationString; // Fallback to original string
      }
    }

    DevLogger.log(durationString);
    List<dynamic> categoriesData = json['service_categories'] as List<dynamic>;
    List<Categories> categories = categoriesData.map((categoryJson) {
      return Categories.fromJson(categoryJson);
    }).toList();
    print(json['staff_service']);
    List<StaffMember2> staffMembers = (json['staff_service'] as List<dynamic>)
        .map((staffJson) => StaffMember2.fromjsonWithNoAvaialability(staffJson))
        .toList();
    print("4");

    final retVal = ServiceModel(
      StaffMember2s: staffMembers,
      categories: categories,
      salonID: id,
      duration: formattedDuration,
      description: json['description'] ?? '',
      id: json['id'] ?? 0,
      image: mainImage,
      title: json['name'] ?? '',
      price: double.tryParse(json['price'] ?? 0) ?? 0.0,
      state: json['accepted'] == 1 ? 'Accepté' : 'Refusé',
      reservationAuClient: json['enable_at_customer_address'] == 1,
      reservationInSalon: json['enable_booking_at_salon'] == 1,
      active: json['enable'] == 1,
      gender: json['genre'] ?? '',
      salon: salonname,
      createdAt: json['created_at'],
      discount_price: json['discount_price'].toString(),
    );
    retVal.toString();
    return retVal;
  }

  @override
  String toString() {
// Log every property
    DevLogger.log('StaffMember2s: ${this.StaffMember2s}');
    DevLogger.log('categories: ${this.categories}');
    DevLogger.log('salonID: ${this.salonID}');
    DevLogger.log('duration: ${this.duration}');
    DevLogger.log('description: ${this.description}');
    DevLogger.log('id: ${this.id}');
    DevLogger.log('image: ${this.image}');
    DevLogger.log('title: ${this.title}');
    DevLogger.log('price: ${this.price}');
    DevLogger.log('state: ${this.state}');
    DevLogger.log('reservationAuClient: ${this.reservationAuClient}');
    DevLogger.log('reservationInSalon: ${this.reservationInSalon}');
    DevLogger.log('active: ${this.active}');
    DevLogger.log('gender: ${this.gender}');
    DevLogger.log('salon: ${this.salon}');
    DevLogger.log('createdAt: ${this.createdAt}');
    DevLogger.log('discount_price: ${this.discount_price}');
    return '';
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
