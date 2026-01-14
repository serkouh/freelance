import 'package:followup/app/data/models/statistics.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dioPack;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:followup/app/Constants/constants.dart';
import 'package:followup/app/modules/auth/providers/dio_client.dart';
import 'package:followup/app/data/models/user_model.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/app/services/auth_service.dart';

class StatisticsProvider extends GetConnect {
  DioClient? _httpClient;
  var userinLocal = Get.find<AuthService>().user;
  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
  late GetStorage _box;

  StatisticsProvider() {
    _box = GetStorage();

    baseUrl = Constants.baseUrlFinal;
    _httpClient = DioClient(baseUrl.toString(), dioPack.Dio());
  }
  final dio = dioPack.Dio();

  Future<StatisticsProvider> init() async {
    _optionsNetwork = _httpClient?.optionsNetwork;
    _optionsCache = _httpClient?.optionsCache;
    return this;
  }

  Future<Statistics> getAllStatistics() async {
    String? token = Get.find<AuthService>().user.value.token;
    dioPack.Response response;
    response = await _httpClient!.getUri(
      Uri.parse(Constants.baseUrlFinal + Constants.get_statistics),
      options: dioPack.Options(
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        followRedirects: false,
        validateStatus: (status) {
          return status! < 500;
        },
      ),
    );
    if (response.statusCode == 200) {
      var map = response.data;

      Statistics statistics = Statistics.fromJson(map);

      return statistics;
    } else {
      var map = response.data;
      final snackBar = SnackBar(
        backgroundColor: Color.fromARGB(255, 207, 28, 5),
        content: Text(
          map["message"].toString(),
          style: TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          label: '',
          onPressed: () {
            Get.focusScope?.unfocus();

            // Some code to undo the change.
          },
        ),
      );

      // Find the ScaffoldMessenger in the widget tree
      // and use it to show a SnackBar.
      ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
    }
    throw Exception('Something wrong try again'.tr);
  }
}
