// ignore_for_file: file_names, avoid_print

import 'dart:convert';
import 'package:dio/dio.dart' as dioPack;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../Constants/constants.dart';
import '../Routes/app_routes.dart';
import '../models/marks.dart';
import '../models/user_login_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/utils.dart';
import 'dio_client.dart';

class  BrandApiProvider extends GetxService {
  DioClient? _httpClient;

  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
late GetStorage _box;

   BrandApiProvider() {
    _box = new GetStorage();

    baseUrl = Constants.baseUrl;
    _httpClient = DioClient(this.baseUrl, dioPack.Dio());
  }
  final dio = dioPack.Dio();

  Future<BrandApiProvider> init() async {
    _optionsNetwork = _httpClient?.optionsNetwork;
    _optionsCache = _httpClient?.optionsCache;
    return this;
  }
 Future<List<Brands>?> getConfirmedBrands(
  ) async {
        String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
     Constants.baseUrlFinal + Constants.getConfirmedBrands,
       options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
     
    );
 if (response.statusCode == 200) {
         var map = response.data;
        if (map["code"] == 200) {
          List<Brands> brandsList = [];
          map["confirmed_brands"].forEach((element) {
            brandsList.add(Brands.fromJson(element));
          });
           _box.write('brandsList', brandsList);
          return brandsList;
        } else {
          Get.showSnackbar(
              Utils.ErrorSnackBar(message: map["message"].toString()));
        }
      }

    

  }

  // Future<List<Brands>> getConfirmedBrandsById(
  //   int page,
  // ) async {
  //       String? token = Get.find<AuthService>().user.value.token;

  //   dioPack.Response response;
  //   response = await _httpClient!.get(
  //    Constants.baseUrlFinal + Constants.getConfirmedBrands,
  //      options: dioPack.Options(headers: {
  //       "Content-Type": "application/json",
  //       "Authorization": "Bearer $token",
  //     }),
  //     queryParameters : {
  //       "page": page,
  //     },
  //   );

  //   if (response.statusCode == 200) {

  //     if (response.statusCode == 200) {
  //        var map = response.data;
  //       if (map["code"] == 200) {
  //         List<Brands> brandsList = [];
  //         // if(map["confirmed_brands"]["data"]){

  //         // }
  //         map["confirmed_brands"]["data"].forEach((element) {
  //           brandsList.add(Brands.fromJson(element));
  //         });
  //          _box.write('brandsList', brandsList);
  //         return brandsList ;
  //       } else {
  //         Get.showSnackbar(
  //             Utils.ErrorSnackBar(message: map["message"].toString()));
  //       }
  //     }
  //   }

    
  //     throw Exception('Failed to fetch categories');
  // }

 }
