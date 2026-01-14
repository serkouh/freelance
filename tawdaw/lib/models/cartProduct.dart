import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'Products.dart';

class CartProduct {
  final int? id;
  final String? name;
  final String? price;
  List<Media>? media;
  RxInt? quantity = 1.obs;
  TextEditingController? filedController = TextEditingController();

  CartProduct({
    this.id,
    this.name,
    this.price,
    this.media,
    this.quantity,
    this.filedController,
  });
}
