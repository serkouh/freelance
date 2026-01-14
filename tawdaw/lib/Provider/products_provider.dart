// ignore_for_file: file_names, avoid_print

import 'dart:convert';

import 'package:dio/dio.dart' as dioPack;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tawdaw/models/Products.dart';
import 'package:tawdaw/models/promotedProducts.dart' as promotedProducts;
import '../Constants/constants.dart';
import '../Routes/app_routes.dart';
import '../services/auth_service.dart';
import '../utils/utils.dart';
import 'dio_client.dart';

class ProductsApiProvider extends GetxService {
  DioClient? _httpClient;

  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
  late GetStorage _box;

  ProductsApiProvider() {
    _box = new GetStorage();

    baseUrl = Constants.baseUrl;
    _httpClient = DioClient(this.baseUrl, dioPack.Dio());
  }
  final dio = dioPack.Dio();

  Future<ProductsApiProvider> init() async {
    _optionsNetwork = _httpClient?.optionsNetwork;
    _optionsCache = _httpClient?.optionsCache;
    return this;
  }

  Future<List<Product>> getAllConfirmedProducts(pageNum
  ) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
      Constants.baseUrlFinal + Constants.getAllConfirmedProducts,
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      queryParameters: {
        "page": pageNum,
      },
    ).timeout(Duration(seconds: 60));

    if (response.statusCode == 402) {
      getAllConfirmedProducts(pageNum);
      // Utils.updateConnectedUserPay(map["error"]["message"], check);
    }
    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<Product> allConfirmedProducts = [];

        map["data"]["data"].forEach((element) {
          allConfirmedProducts.add(Product.fromJson(element));
        });
        return allConfirmedProducts;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }

    throw Exception('Failed to fetch categories');
  }

  Future<List<Product>> getPopularProducts(
    pageNum
  ) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
      Constants.baseUrlFinal + Constants.getPopularProducts,
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      queryParameters: {
        "page": pageNum,
      },
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<Product> popularProducts = [];
        // if(map["confirmed_brands"]["data"]){

        // }
        map["data"]["data"].forEach((element) {
          popularProducts.add(Product.fromJson(element));
        });
        return popularProducts;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }

    throw Exception('Failed to fetch categories');
  }

  Future<List<promotedProducts.PromotedProducts>> getPromotedProducts(
    
  ) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
      Constants.baseUrlFinal + Constants.promotedProducts,
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      // queryParameters: {
      //   "page": pageNum,
      // },
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<promotedProducts.PromotedProducts> promotedProductsList = [];
        // if(map["confirmed_brands"]["data"]){

        // }
        map["promoted_products"].forEach((element) {
          promotedProductsList
              .add(promotedProducts.PromotedProducts.fromJson(element));
        });
        return promotedProductsList;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }

    throw Exception('Failed to fetch categories');
  }

  Future<List<Product>> getAllConfirmedProductsByBrand(
    int id,
    int page,
  ) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
      "${Constants.baseUrlFinal + Constants.getAllConfirmedProductsByBrand}/$id",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token ",
      }),
      // queryParameters: {
      //   "page": page,
      // },
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<Product> allProductsByBrand = [];
        // if(map["confirmed_brands"]["data"]){

        // }
        map["data"].forEach((element) {
          allProductsByBrand.add(Product.fromJson(element));
        });
        return allProductsByBrand;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }

    throw Exception('Something wrong try again'.tr);
  }

  Future<List<Product>> getAllConfirmedProductsBySubCategory(
    int id,
    int page,
  ) async {
    dioPack.Response response;
    String? token = Get.find<AuthService>().user.value.token;

    response = await _httpClient!.get(
      "${Constants.baseUrlFinal + Constants.getAllConfirmedProductsBySubCategory}/$id",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      queryParameters: {
        "page": page,
      },
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<Product> allProductsBySubCategory = [];
        // if(map["confirmed_brands"]["data"]){

        // }
        map["data"]["data"].forEach((element) {
          allProductsBySubCategory.add(Product.fromJson(element));
        });
        return allProductsBySubCategory;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }
    throw Exception('Something wrong try again'.tr);
  }

  Future<List<Product>> getAllConfirmedProductsByCategory(
    int id,
    page
  ) async {
    dioPack.Response response;
    String? token = Get.find<AuthService>().user.value.token;

    response = await _httpClient!.get(
      "${Constants.baseUrlFinal + Constants.getAllConfirmedProductsByCategory}/$id",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      queryParameters: {
        "page": page,
      },
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<Product> allProductsByCategory = [];
        // if(map["confirmed_brands"]["data"]){

        // }
        map["data"]["data"].forEach((element) {
          allProductsByCategory.add(Product.fromJson(element));
        });
        return allProductsByCategory;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }
    throw Exception('Something wrong try again'.tr);
  }

  Future<List<Product>> getFavoriteProducts(
    int page,
  ) async {
    dioPack.Response response;
    String? token = Get.find<AuthService>().user.value.token;
    String? userId = Get.find<AuthService>().user.value.userData!.id.toString();

    response = await _httpClient!.get(
      "${Constants.baseUrlFinal + Constants.getFavoriteProducts}/$userId",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      queryParameters: {
        "page": page,
      },
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<Product> allFavoriteProducts = [];
        // if(map["confirmed_brands"]["data"]){

        // }
        map["favorite products"]["data"].forEach((element) {
          allFavoriteProducts.add(Product.fromJson(element));
        });
        return allFavoriteProducts;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }
    throw Exception('Something wrong try again'.tr);
  }

  Future<int?> putFavoriteProducts(Product product) async {
    dioPack.Response response;
    String? token = Get.find<AuthService>().user.value.token;

    final body = jsonEncode({
      "user_id": "${Get.find<AuthService>().user.value.userData!.id}",
      "product_id": "${product.id}",
    });

    response = await _httpClient!.post(
      Constants.baseUrlFinal + Constants.putFavoriteProducts,
      data: body,
      options: dioPack.Options(
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        return response.statusCode;
      } else {
        putFavoriteProducts(product);
        // Get.showSnackbar(
        //     Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }
  }

  Future<int?> deleteFavoriteProducts(Product body) async {
    dioPack.Response response;
    String? token = Get.find<AuthService>().user.value.token;
    String? userId = Get.find<AuthService>().user.value.userData!.id.toString();

    response = await _httpClient!.delete(
      "${Constants.baseUrlFinal}${Constants.api}/user/$userId${Constants.deleteFavoriteProducts}/${body.id}",
      options: dioPack.Options(
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        return response.statusCode;
      }
      if (map["code"] == 224) {
        return response.statusCode;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }
  }

  Future<int?> askForDevis(Product product) async {
    dioPack.Response response;
    var userId = Get.find<AuthService>().user.value.userData!.id;
    var token = Get.find<AuthService>().user.value.token;
    final body = jsonEncode({
      "user_id": "$userId",
      "product_id": "${product.id}",
    });
    response = await _httpClient!
        .postUri(Uri.parse(Constants.baseUrlFinal + Constants.askForDevis),
            options: dioPack.Options(headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            }),
            data: body);

    Get.log(response.statusCode.toString());
    Get.log(response.data.toString());
    var map = response.data;

    if (response.statusCode == 200) {
      if (map["code"] == 200) {
        return map["code"];
      }
      if (map["code"] == 224) {
        return map["code"];
      }
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
      // Utils.updateConnectedUserLogin(user, check);
    }

    // if (response.statusCode == 402) {
    //   // Utils.updateConnectedUserPay(map["error"]["message"], check);
    // }
  }

  Future<List<Product>> recentViewedProducts(
  ) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
      Constants.baseUrlFinal + Constants.recentViewedProducts,
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
     
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        List<Product> recentViewedProducts = [];
        // if(map["confirmed_brands"]["data"]){

        // }

        map["recent viewed product"].forEach((element) {
          recentViewedProducts.add(Product.fromJson(element["product"]));
        });
        return recentViewedProducts;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }

    throw Exception('Failed to fetch categories');
  }

  Future<int?> saveRecentProducts(Product product) async {
    dioPack.Response response;
    String? token = Get.find<AuthService>().user.value.token;

    final body = jsonEncode({
      "user_id": "${Get.find<AuthService>().user.value.userData!.id}",
      "product_id": "${product.id}",
    });

    response = await _httpClient!.post(
      Constants.baseUrlFinal + Constants.saveRecentViewedProducts,
      data: body,
      options: dioPack.Options(
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );

    if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        return response.statusCode;
      } else {
        saveRecentProducts(product);
        // Get.showSnackbar(
        //     Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }
  }
}
