class SubscriptionPack {
  int id;
  String label;
  String price;
  String description;
  int maxSalon;
  int maxStaff;
  int maxService;
  String status;
  DateTime createdAt;
  DateTime updatedAt;
  String priceMonthly;
  int clientMessage;
  int infoVisible;

  SubscriptionPack({
    required this.id,
    required this.label,
    required this.price,
    required this.description,
    required this.maxSalon,
    required this.maxStaff,
    required this.maxService,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.priceMonthly,
    required this.clientMessage,
    required this.infoVisible,
  });

  factory SubscriptionPack.fromJson(Map<String, dynamic> json) {
    return SubscriptionPack(
      id: json['id'],
      label: json['label'],
      price: json['price'],
      description: json['description'],
      maxSalon: json['max_salon'],
      maxStaff: json['max_staff'],
      maxService: json['max_service'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      priceMonthly: json['price_monthly'],
      clientMessage: json['client_message'],
      infoVisible: json['info_visible'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['label'] = this.label;
    data['price'] = this.price;
    data['description'] = this.description;
    data['max_salon'] = this.maxSalon;
    data['max_staff'] = this.maxStaff;
    data['max_service'] = this.maxService;
    data['status'] = this.status;
    data['created_at'] = this.createdAt.toIso8601String();
    data['updated_at'] = this.updatedAt.toIso8601String();
    data['price_monthly'] = this.priceMonthly;
    data['client_message'] = this.clientMessage;
    data['info_visible'] = this.infoVisible;
    return data;
  }

  @override
  String toString() {
    return 'Subscription{id: $id, label: $label, price: $price, description: $description, maxSalon: $maxSalon, maxStaff: $maxStaff, maxService: $maxService, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, priceMonthly: $priceMonthly, clientMessage: $clientMessage, infoVisible: $infoVisible}';
  }
}
