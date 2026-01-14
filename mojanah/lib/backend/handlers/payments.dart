class PaymentMethod {
  int id;
  String label;
  String description;
  DateTime createdAt;
  DateTime updatedAt;
  DateTime? deletedAt;

  PaymentMethod({
    required this.id,
    required this.label,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'],
      label: json['label'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'])
          : null,
    );
  }

  void printPaymentMethod() {
    print('ID: $id');
    print('Label: $label');
    print('Description: $description');
    print('Created At: $createdAt');
    print('Updated At: $updatedAt');
    print('Deleted At: ${deletedAt ?? 'Not deleted'}');
  }
}
