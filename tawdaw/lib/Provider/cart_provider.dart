// ignore_for_file: file_names, avoid_print

import 'dart:convert';
import 'package:dio/dio.dart' as dioPack;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:tawdaw/models/Products.dart';
import 'package:tawdaw/models/cart.dart';
import '../Constants/constants.dart';
import '../Routes/app_routes.dart';
import '../models/cartProduct.dart';
import '../models/marks.dart';
import '../models/user_login_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/utils.dart';
import 'dio_client.dart';

class CartApiProvider extends GetxService {
  DioClient? _httpClient;

  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
  late GetStorage _box;

  CartApiProvider() {
    _box = new GetStorage();

    baseUrl = Constants.baseUrl;
    _httpClient = DioClient(this.baseUrl, dioPack.Dio());
  }
  final dio = dioPack.Dio();

  Future<CartApiProvider> init() async {
    _optionsNetwork = _httpClient?.optionsNetwork;
    _optionsCache = _httpClient?.optionsCache;
    return this;
  }

  Future<List<Cart>?> getCartProducts() async {
    String? token = Get.find<AuthService>().user.value.token;
    var userId = Get.find<AuthService>().user.value.userData!.id;
    var request = "${Constants.baseUrlFinal + Constants.CartProducts}/$userId";
    dioPack.Response response;
    response = await _httpClient!.get(
      request,
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<Cart> cartProductList = [];
        List cart_products = map["cart_products"];
        if (cart_products.isNotEmpty) {
          map["cart_products"][0]["cartproducts"].forEach((element) {
            cartProductList.add(Cart.fromJson(element));
          });
          _box.write('cartProductList', cartProductList);
          return cartProductList;
        } else if (cart_products.isEmpty) {
          return cartProductList;
        }
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }
  }

  Future<int?> removeProductCart(id) async {
    String? token = Get.find<AuthService>().user.value.token;
    String? userId = Get.find<AuthService>().user.value.userData!.id.toString();

    dioPack.Response response;
    response = await _httpClient!.delete(
      Constants.baseUrlFinal + Constants.deleteCartProducts,
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      data: {"user_id": userId, "product_id": id.toString()},
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        return map["code"];
      }
    }
  }

  Future<int?> addToCart(Product product, qte) async {
    String? token = Get.find<AuthService>().user.value.token;
    String? userId = Get.find<AuthService>().user.value.userData!.id.toString();
    // print(qte);
    dioPack.Response response;
    response = await _httpClient!.postUri(
      Uri.parse("${Constants.baseUrlFinal + Constants.addToCart}"),
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      data: {
        "user_id": userId,
        "product_id": product.id,
        "quantite": int.parse(qte.toString())
      },
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        return map["code"];
      }
      if (map["code"] == 422) {
        return map["code"];
      }
    }
  }

  Future<int?> changeQte(CartProduct product, qte) async {
    String? token = Get.find<AuthService>().user.value.token;
    String? userId = Get.find<AuthService>().user.value.userData!.id.toString();

    dioPack.Response response;
    response = await _httpClient!.post(
      '${Constants.baseUrlFinal + Constants.changeQte}/${product.id}',
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      data: {"user_id": userId, "qte": qte.toString()},
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        return map["code"];
      } else {
        changeQte(product, qte);
      }
    }
  }
}
