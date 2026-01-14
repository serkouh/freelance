// ignore_for_file: file_names, avoid_print

import 'dart:convert';

import 'package:dio/dio.dart' as dioPack;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../Constants/constants.dart';
import '../Routes/app_routes.dart';
import '../models/Categories.dart';
import '../models/SubCategories.dart';
import '../services/auth_service.dart';
import '../utils/utils.dart';
import 'dio_client.dart';

class CategoryApiProvider extends GetxService {
  DioClient? _httpClient;

  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
  late GetStorage _box;

  CategoryApiProvider() {
    _box = new GetStorage();

    baseUrl = Constants.baseUrl;
    _httpClient = DioClient(this.baseUrl, dioPack.Dio());
  }
  final dio = dioPack.Dio();

  Future<CategoryApiProvider> init() async {
    _optionsNetwork = _httpClient?.optionsNetwork;
    _optionsCache = _httpClient?.optionsCache;
    return this;
  }
Future<List<Categories>> getAllCategories(
    int page,
  ) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
      Constants.baseUrlFinal + Constants.categories,
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      // queryParameters: {
      //   "page": page,
      // },
    );

    if (response.statusCode == 200) {
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
      Get.log(response.statusCode.toString());
      if (response.statusCode == 200) {
         var map = response.data;
        if (map["code"] == 200) {
          List<Categories> categoriesList = [];
          map["categories"].forEach((element) {
            categoriesList.add(Categories.fromJson(element));
          });
           _box.write('categoriesList', categoriesList);
          return categoriesList;
        } else {
          Get.showSnackbar(
              Utils.ErrorSnackBar(message: map["message"].toString()));
        }
      }
    }

    
      throw Exception('Failed to fetch categories');

  }

  Future<List<Subcategories>> getAllSousCategories(
    int id,
    int page,
  ) async {
    String? token = Get.find<AuthService>().user.value.token;
    List<Subcategories> list = [];

    dioPack.Response response;
    response = await _httpClient!.get(
     "${ Constants.baseUrlFinal + Constants.categories2}/$id${Constants.subCategories}",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      // queryParameters: {
      //   "page": page,
      // },
    );
    if (response.statusCode == 200) {
      
      var map = response.data;

      if (map["code"] == 200) {
            List<Subcategories> subCategoriesList = [];
          map["subcategories"].forEach((element) {
            subCategoriesList.add(Subcategories.fromJson(element));
          });
           _box.write('subcategories', subCategoriesList);
          return subCategoriesList;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }

    return list;
  }


Future<List<Subcategories>> getSousCategoriesByCategoryId(
    int id,
    int page,
  ) async {
    String? token = Get.find<AuthService>().user.value.token;
    List<Subcategories> list = [];

    dioPack.Response response;
    response = await _httpClient!.get(
     "${ Constants.baseUrlFinal + Constants.categories2}/$id${Constants.subCategories}",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      // queryParameters: {
      //   "page": page,
      // },
    );
    if (response.statusCode == 200) {
      
      var map = response.data;

      if (map["code"] == 200) {
            List<Subcategories> subCategoriesList = [];
          map["subcategories"].forEach((element) {
            subCategoriesList.add(Subcategories.fromJson(element));
          });
           _box.write('subcategories', subCategoriesList);
          return subCategoriesList;
      } else {
        Get.showSnackbar(
            Utils.ErrorSnackBar(message: map["message"].toString()));
      }
    }

    return list;
  }

  }
