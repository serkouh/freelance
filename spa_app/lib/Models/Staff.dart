class Staff {
  final String name;
  final String id;

  Staff({
    required this.name,
    required this.id,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      name: json['name'] ?? '',
      id: json['id'] ?? '',
    );
  }
}
