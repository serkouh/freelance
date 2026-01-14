class UserModel {
  UserModel({
    required this.email,
    required this.name,
    required this.phoneNumber,
    required this.city,
    required this.address,
    required this.description,
    required this.companyName,
  });
  late final String email;
  late final String name;
  late final String phoneNumber;
  late final String city;
  late final String address;
  late final String description;
  late final String companyName;
  
  UserModel.fromJson(Map<String, dynamic> json){
    email = json['email'];
    name = json['name'];
    phoneNumber = json['phone_number'];
    city = json['city'];
    address = json['address'];
    description = json['description'];
    companyName = json['company_name'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['email'] = email;
    _data['name'] = name;
    _data['phone_number'] = phoneNumber;
    _data['city'] = city;
    _data['address'] = address;
    _data['description'] = description;
    _data['company_name'] = companyName;
    return _data;
  }
}