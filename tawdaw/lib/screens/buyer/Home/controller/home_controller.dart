import 'dart:developer';

import 'package:get/get.dart';

import '../../../../utils/assets.dart';

class HomeController extends GetxController {
  var isLoading = false.obs;
  var images = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    images.value = [
      // banner1,
      // banner2,
      // banner3,
      banner4,
      banner5,
      banner6,
      banner7,
      banner9,
    ];
  }
}
