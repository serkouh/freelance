class Prestataire {
  final String id;
  final String name;
  final String avatarUrl;
  final String city;
  final String cityAR;
  final String cityEN;
  final String diponiilite;
  final String job;
  final String jobAR;
  final String jobEN;
  final String job_icon;
  final double rating;
  final int numberOfReviews;
  final String isAvailable;
  final String Adress;
  final String description;
  String cat;
  String catAR;
  String catEN;
  String title;
  double lont;
  double lat;
  Prestataire({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.rating,
    required this.job,
    required this.jobAR,
    required this.jobEN,
    required this.job_icon,
    required this.diponiilite,
    required this.city,
    required this.cityAR,
    required this.cityEN,
    required this.Adress,
    required this.description,
    required this.numberOfReviews,
    required this.isAvailable,
    required this.cat,
    required this.catAR,
    required this.catEN,
    required this.title,
    required this.lont,
    required this.lat,
  });
}
