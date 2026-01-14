import 'package:get/get.dart';
import 'package:dio/dio.dart' as dioPack;

import '../Provider/products_provider.dart';
import '../models/Products.dart';

class ProductsRepository {
  late ProductsApiProvider productsApiProvider;

  ProductsRepository() {
    productsApiProvider = Get.put(ProductsApiProvider());
  }

  // Future<List<dynamic>> getAllConfirmedProducts() {
  //   return productsApiProvider.getAllConfirmedProducts();
  // }

  // Future<List<dynamic>> getPopularProducts() {
  //   return productsApiProvider.getPopularProducts();
  // }

  Future<List<dynamic>> getAllConfirmedProductsByBrand(
    int id,
    int page,
  ) {
    return productsApiProvider.getAllConfirmedProductsByBrand(id, page);
  }

  Future<List<dynamic>> getAllConfirmedProductsBySubCategory(
    int id,
    int page,
  ) {
    return productsApiProvider.getAllConfirmedProductsBySubCategory(id, page);
  }

  Future<List<dynamic>> getFavoriteProducts(
    int userUd,
    int page,
  ) {
    return productsApiProvider.getFavoriteProducts(page);
  }

 Future<int?> askForDevis(Product product) {
    return productsApiProvider.askForDevis(product);
  }


}
