import 'package:radiologieapp/backend/OffersController.dart';

class JobApplication {
  final int id;
  final String user;
  final String jobTitle;
  final String status;
  final String message;
  final String appliedDate;
  final Job job;

  JobApplication({
    required this.id,
    required this.user,
    required this.jobTitle,
    required this.status,
    required this.message,
    required this.appliedDate,
    required this.job,
  });

  // Factory method to create an instance from JSON
  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
        id: json['id'],
        user: json['user'],
        jobTitle: json['jobTitle'],
        status: json['status'],
        message: json['Message'],
        appliedDate: json['appliedDate'],
        job: Job.fromJson(json['JobOffer']));
  }

  // Method to convert an instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user,
      'jobTitle': jobTitle,
      'status': status,
      'Message': message,
      'appliedDate': appliedDate,
    };
  }
}
