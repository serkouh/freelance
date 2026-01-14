import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dioPack;
import 'package:tawdaw/models/Products.dart';
import 'package:tawdaw/models/cart.dart';
import 'package:tawdaw/models/marks.dart';

import '../Provider/Brand_provider.dart';
import '../Provider/auth_provider.dart';

import '../Provider/cart_provider.dart';
import '../models/cartProduct.dart';
import '../models/user_login_model.dart';
import '../models/user_model.dart';

class CartRepository {
  late CartApiProvider _CartApiProvider;

  CartRepository() {
    _CartApiProvider = Get.put(CartApiProvider());
  }

  Future<List<Cart>?> getCartProducts() {
    return _CartApiProvider.getCartProducts();
  }

  Future<int?> addToCart(Product product, int qte) {
    return _CartApiProvider.addToCart(product, qte);
  }

  Future<int?> removeProductCart(id) {
    return _CartApiProvider.removeProductCart(id);
  }

  Future<int?> changeQte(CartProduct product, qte) {
    return _CartApiProvider.changeQte(product, qte);
  }
}
