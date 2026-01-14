class Car {
  final int id;
  final String constructorName; // Updated attribute name
  final String model; // Updated attribute name
  final String year; // Updated attribute name
  final String color;
  final String matricule;
  final int numberOfSeats; // Updated attribute name
  final int userId;
  final int categoryId;
  final String entrepriseId; // Updated attribute name
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int valid; // Updated attribute name
  final int connect; // Updated attribute name
  final String? validationMessage; // Updated attribute name
  final String imageUrl;
  final String catid;
  final String catname;

  Car({
    required this.id,
    required this.constructorName,
    required this.model,
    required this.year,
    required this.color,
    required this.matricule,
    required this.numberOfSeats,
    required this.userId,
    required this.categoryId,
    required this.entrepriseId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.valid,
    required this.connect,
    this.validationMessage,
    required this.imageUrl,
    required this.catid,
    required this.catname,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    List<dynamic> mediaList = json['media'] ?? [];
    String avatarUrl =
        "https://cdn0.iconfinder.com/data/icons/cars-and-transportation-glyph/96/17-512.png";
    for (var media in mediaList) {
      if (media['collection_name'] == 'image' && !avatarUrl.contains(".pdf")) {
        avatarUrl = media['original_url'];
        break;
      }
    }

    return Car(
      id: json['id'],
      constructorName: json['constractor_name'],
      model: json['model'] ?? 'unfound',
      year: json['year'] ?? 'unfound',
      color: json['color'] ?? 'unfound',
      matricule: json['matricule'] ?? 'unfound',
      numberOfSeats: json['number_of_seats'],
      userId: json['user_id'],
      categoryId: json['category_id'],
      entrepriseId:
          json['entreprise_id'].toString(), // Can be null, hence dynamic type
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
      valid: json['valid'],
      connect: json['connect'],
      validationMessage: json['validation_message'] ?? '',
      imageUrl: avatarUrl,
      catid: json['category']?['id']?.toString() ??
          json['category_id']?.toString() ??
          'unfound',
      catname: json['category']?['label']?.toString() ??
          json['category']?['label']?.toString() ??
          'unfound',
    );
  }
}

class BigCar {
  final int id;
  final String constructorName;
  final String model;
  final String year;
  final String color;
  final String matricule;
  final int numberOfSeats;
  final int userId;
  final int categoryId;
  final dynamic entrepriseId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int valid;
  final int connect;
  final String? validationMessage;
  final String capacityCertificateUrl;
  final String taxiLicenseUrl;
  final String registrationCertificateUrl;
  final String insuranceCertificateUrl;
  final String technicalControlUrl;
  final String? assurancedata;
  final String image;

  BigCar({
    required this.id,
    required this.constructorName,
    required this.assurancedata,
    required this.model,
    required this.year,
    required this.color,
    required this.matricule,
    required this.numberOfSeats,
    required this.userId,
    required this.categoryId,
    required this.entrepriseId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.valid,
    required this.connect,
    this.validationMessage,
    required this.capacityCertificateUrl,
    required this.taxiLicenseUrl,
    required this.registrationCertificateUrl,
    required this.insuranceCertificateUrl,
    required this.technicalControlUrl,
    required this.image,
  });

  factory BigCar.fromJson(Map<String, dynamic> json) {
    String defaultImageUrl = "";

    String capacityCertificateUrl = defaultImageUrl;
    String taxiLicenseUrl = defaultImageUrl;
    String registrationCertificateUrl = defaultImageUrl;
    String insuranceCertificateUrl = defaultImageUrl;
    String technicalControlUrl = defaultImageUrl;
    String mainImageUrl = defaultImageUrl;
    List<dynamic> mediaList = json['media'] ?? [];
    for (var media in mediaList) {
      switch (media['collection_name']) {
        case 'capacity_certificate':
          capacityCertificateUrl = media['original_url'];
          break;
        case 'taxi_license':
          taxiLicenseUrl = media['original_url'];
          break;
        case 'certificat_immatriculation':
          registrationCertificateUrl = media['original_url'];
          break;
        case 'insurance_certificate':
          insuranceCertificateUrl = media['original_url'];
          break;
        case 'control_technique':
          technicalControlUrl = media['original_url'];
          break;
        case 'image':
          mainImageUrl = media['original_url'];
          break;
      }
    }

    return BigCar(
      assurancedata: json['date_expiration_assurance'],
      id: json['id'] as int,
      constructorName: json['constractor_name'] as String,
      model: json['model'] as String,
      year: json['year'] as String,
      color: json['color'] as String,
      matricule: json['matricule'] as String,
      numberOfSeats: json['number_of_seats'] as int,
      userId: json['user_id'] as int,
      categoryId: json['category_id'] as int,
      entrepriseId: json['entreprise_id'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
      valid: json['valid'] as int,
      connect: json['connect'] as int,
      validationMessage: json['validation_message'] as String?,
      capacityCertificateUrl: capacityCertificateUrl,
      taxiLicenseUrl: taxiLicenseUrl,
      registrationCertificateUrl: registrationCertificateUrl,
      insuranceCertificateUrl: insuranceCertificateUrl,
      technicalControlUrl: technicalControlUrl,
      image: mainImageUrl,
    );
  }
}
