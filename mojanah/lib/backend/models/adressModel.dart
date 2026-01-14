class Address {
  final String address;

  final double latitude;
  final double longitude;

  Address({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  @override
  String toString() {
    return 'Address: $address, Latitude: $latitude, Longitude: $longitude';
  }
}
