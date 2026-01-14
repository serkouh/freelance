class Car {
  final int id;
  final String label;
  final String title;
  final String coefficient;
  final String taxe;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  String priceReservations;
  final String imageUrl;
  final String PriceSmall;

  Car({
    required this.id,
    required this.label,
    required this.title,
    required this.coefficient,
    required this.taxe,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.priceReservations,
    required this.imageUrl,
    required this.PriceSmall,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    const String defaultImageUrl =
        'https://cdn-icons-png.flaticon.com/512/9864/9864556.png';

    final List<dynamic>? mediaList = json['media'];
    final String imageUrl = mediaList != null && mediaList.isNotEmpty
        ? mediaList[0]['original_url']
        : defaultImageUrl;
    print("hicham screen");
    print(json);
    print("hicham screen media");
    print(json['media']);

    return Car(
      PriceSmall: json['promotion'].toString() != 'null'
          ? json['promotion'].toString()
          : '0',
      id: json['id'] as int,
      label: json['label'] as String,
      title: json['title'] as String,
      coefficient: json['coefficient']?.toString() ?? 'unfound',
      taxe: json['taxe']?.toString() ?? 'unfound',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
      priceReservations: json['price_reservations']?.toString() ?? 'unfound',
      imageUrl: imageUrl,
    );
  }
}
