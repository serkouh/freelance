import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';

class Place {
  final int id;
  final String label;
  final String address;
  final Map<String, double>? coordinates;
  final int userId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final dynamic deletedAt;

  Place({
    required this.id,
    required this.label,
    required this.address,
    required this.coordinates,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'],
      label: json['label'],
      address: json['address'],
      coordinates: json['coordinats'] != null
          ? _parseCoordinates(json['coordinats'])
          : null,
      userId: json['user_id'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'],
    );
  }

  static Map<String, double>? _parseCoordinates(String? coordinats) {
    if (coordinats == null) return null;
    final Map<String, dynamic> parsedJson = json.decode(coordinats);
    return {
      'lat': parsedJson['lat']?.toDouble() ?? 0,
      'long': parsedJson['long']?.toDouble() ?? 0,
    };
  }

  static Map<String, double>? parseCoordinatesFromLatlin(LatLng? coordinats) {
    if (coordinats == null) return null;
    return {
      'lat': coordinats.latitude,
      'long': coordinats.longitude,
    };
  }
}
