import 'package:flutter/material.dart';

class ServiceReady {
  String productName;
  double productPrice;
  double quantity;
  String mainImage;
  List<String> subImages;
  double rating;
  int reviewCount;
  int id;

  ServiceReady({
    required this.productName,
    required this.productPrice,
    required this.quantity,
    required this.mainImage,
    required this.subImages,
    required this.rating,
    required this.reviewCount,
    required this.id,
  });
}
