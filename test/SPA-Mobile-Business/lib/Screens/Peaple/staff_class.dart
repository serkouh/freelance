class StaffMember {
  final String avatarUrl;
  final String idsalon;
  final String name;
  final String id;
  final String role;
  final String email;
  final String phoneNumber;
  final Function onEditPressed;
  List<StaffAvailability> availability;
  StaffMember({
    required this.avatarUrl,
    required this.idsalon,
    required this.name,
    required this.role,
    required this.id,
    required this.email,
    required this.phoneNumber,
    required this.onEditPressed,
    required this.availability,
  });
  factory StaffMember.fromJson(Map<String, dynamic> json) {
    List<StaffAvailability> availability = (json['staff_availability']
            as List<dynamic>)
        .map((availabilityJson) => StaffAvailability.fromJson(availabilityJson))
        .toList();

    return StaffMember(
      avatarUrl: json['user']['media'][0]['original_url'],
      idsalon: json['user']['salon_user'][0]['salon_id'].toString(),
      name: json['user']['name'],
      role: json['user']['role'],
      id: json['user']['id'].toString(),
      email: json['user']['email'],
      phoneNumber: json['user']['phone_number'] ?? '',
      onEditPressed: () {
        print('Edit button pressed');
      },
      availability: availability,
    );
  }
  factory StaffMember.fromStaffMember2(StaffMember2 staffMember2) {
    return StaffMember(
      avatarUrl: staffMember2.avatarUrl,
      idsalon: staffMember2.idsalon,
      name: staffMember2.name,
      role: staffMember2.role,
      id: staffMember2.id,
      email: staffMember2.email,
      phoneNumber: staffMember2.phoneNumber,
      onEditPressed: staffMember2.onEditPressed,
      availability: staffMember2.availability,
    );
  }
}

class StaffAvailability {
  final int id;
  final String day;
  final String startAt;
  final String endAt;
  final String description;
  final int staffId;

  StaffAvailability({
    required this.id,
    required this.day,
    required this.startAt,
    required this.endAt,
    required this.description,
    required this.staffId,
  });

  factory StaffAvailability.fromJson(Map<String, dynamic> json) {
    return StaffAvailability(
      id: json['id'],
      day: json['day'],
      startAt: json['start_at'],
      endAt: json['end_at'],
      description: json['description'],
      staffId: json['staff_id'],
    );
  }

  factory StaffAvailability.fromMap(Map<String, dynamic> map) {
    return StaffAvailability(
      id: map['id'],
      day: map['day'],
      startAt: map['start_at'],
      endAt: map['end_at'],
      description: map['description'],
      staffId: map['staff_id'],
    );
  }
}

class StaffMember2 {
  final String avatarUrl;
  final String idsalon;
  final String name;
  final String id;
  final String role;
  final String email;
  final String phoneNumber;
  final Function onEditPressed;
  List<StaffAvailability> availability;
  StaffMember2({
    required this.avatarUrl,
    required this.idsalon,
    required this.name,
    required this.role,
    required this.id,
    required this.email,
    required this.phoneNumber,
    required this.onEditPressed,
    required this.availability,
  });
  factory StaffMember2.fromJson(Map<String, dynamic> json) {
    List<StaffAvailability> availability = (json['user']['staff_availability']
            as List<dynamic>)
        .map((availabilityJson) => StaffAvailability.fromJson(availabilityJson))
        .toList();
    List<dynamic> mediaList = json['user']['media'] as List<dynamic>;

    String mainImage = mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';
    return StaffMember2(
      avatarUrl: mainImage,
      idsalon: json['salon_id'].toString(),
      name: json['user']['name'],
      role: json['user']['role'],
      id: json['user']['id'].toString(),
      email: json['user']['email'],
      phoneNumber: json['user']['phone_number'] ?? '',
      onEditPressed: () {
        print('Edit button pressed');
      },
      availability: availability,
    );
  }
  factory StaffMember2.fromjsonWithNoAvaialability(Map<String, dynamic> json) {
    List<StaffAvailability> availabilitytemp = [];
    return StaffMember2(
      avatarUrl: "mainImage",
      idsalon: json['service_id'].toString(),
      name: json['staff'][0]['name'],
      role: json['staff'][0]['role'],
      id: json['staff'][0]['id'].toString(),
      email: json['staff'][0]['email'],
      phoneNumber: json['staff'][0]['phone_number'] ?? '',
      onEditPressed: () {
        print('Edit button pressed');
      },
      availability: availabilitytemp,
    );
  }
}

class StaffAvailability2 {
  final int id;
  final String day;
  final String startAt;
  final String endAt;
  final String description;
  final int staffId;

  StaffAvailability2({
    required this.id,
    required this.day,
    required this.startAt,
    required this.endAt,
    required this.description,
    required this.staffId,
  });

  factory StaffAvailability2.fromJson(Map<String, dynamic> json) {
    print(json);
    return StaffAvailability2(
      id: json['id'],
      day: json['day'],
      startAt: json['start_at'],
      endAt: json['end_at'],
      description: json['description'],
      staffId: json['staff_id'],
    );
  }

  factory StaffAvailability2.fromMap(Map<String, dynamic> map) {
    return StaffAvailability2(
      id: map['id'],
      day: map['day'],
      startAt: map['start_at'],
      endAt: map['end_at'],
      description: map['description'],
      staffId: map['staff_id'],
    );
  }
}

class SalonAvailability {
  final int id;
  final String day;
  final String startAt;
  final String endAt;
  final String description;
  final int staffId;

  SalonAvailability({
    required this.id,
    required this.day,
    required this.startAt,
    required this.endAt,
    required this.description,
    required this.staffId,
  });

  factory SalonAvailability.fromJson(Map<String, dynamic> json) {
    print(json);
    return SalonAvailability(
      id: json['id'],
      day: json['day'],
      startAt: json['start_at'],
      endAt: json['end_at'],
      description: json['description'],
      staffId: json['salon_id'],
    );
  }

  factory SalonAvailability.fromMap(Map<String, dynamic> map) {
    return SalonAvailability(
      id: map['id'],
      day: map['day'],
      startAt: map['start_at'],
      endAt: map['end_at'],
      description: map['description'],
      staffId: map['salon_id'],
    );
  }
}
