class Client {
  final int id;
  final String name;
  final String role;
  final String? phoneNumber;
  final String email;
  final String? emailVerifiedAt;
  final String createdAt;
  final String updatedAt;
  final String subscription;
  final dynamic belongsToSpaOwner;
  final int enabled;

  Client({
    required this.id,
    required this.name,
    required this.role,
    required this.phoneNumber,
    required this.email,
    required this.emailVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.subscription,
    required this.belongsToSpaOwner,
    required this.enabled,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      role: json['role'],
      phoneNumber: json['phone_number'],
      email: json['email'],
      emailVerifiedAt: json['email_verified_at'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      subscription: json['subscription'],
      belongsToSpaOwner: json['belongsToSpaOwner'],
      enabled: json['enabled'],
    );
  }

  static List<Client> listFromJson(List<dynamic> jsonList) {
    return jsonList.map((json) => Client.fromJson(json)).toList();
  }
}
