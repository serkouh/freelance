import 'package:flutter/material.dart';

class Job {
  final int id;
  final String title;
  final String postedBy;
  final String description;
  final String modalite;
  final String location;
  final double salary;
  final DateTime startDate;
  final DateTime endDate;
  final double lontitude;
  final double latitude;
  final String applicationsCount;
  List<String> images;
  GlobalKey key = GlobalKey();
  Job({
    required this.id,
    required this.title,
    required this.postedBy,
    required this.description,
    required this.modalite,
    required this.location,
    required this.salary,
    required this.startDate,
    required this.endDate,
    required this.lontitude,
    required this.latitude,
    required this.applicationsCount,
    required this.images,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    List<String> modalite = List<String>.from(json['Modalite']);
    String modaliteString = modalite.join(', ');
    print(
      double.parse(json['Longitude'].toString()),
    );
    print(
      double.parse(json['Latitude'].toString()),
    );
    return Job(
      id: json['id'],
      title: json['title'] ?? 'title null',
      postedBy: json['postedBy'] ?? 'posted by null',
      description: json['description'] ?? 'description null',
      modalite: modaliteString,
      location: json['location'] ?? 'location null',
      salary: double.parse(json['salary'].toString()),
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      applicationsCount: json['applicationsCount']?.toString() ?? '',
      latitude: double.parse(json['Latitude'].toString()),
      lontitude: double.parse(json['Longitude'].toString()),
      images: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'postedBy': postedBy,
      'description': description,
      'Modalite': modalite,
      'location': location,
      'salary': salary,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'applicationsCount': applicationsCount,
      'latitude': latitude.toString(),
      'lontitude': lontitude.toString(),
    };
  }
}
