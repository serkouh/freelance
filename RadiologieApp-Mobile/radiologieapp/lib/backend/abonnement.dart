class Abonnement {
  final int id;
  final String name;
  final double price;
  final int duration;
  final DateTime createdAt;
  final DateTime updatedAt;

  Abonnement({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Abonnement.fromJson(Map<String, dynamic> json) {
    return Abonnement(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      duration: json['duration'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
