import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:tawdaw/Values/AppTheme.dart';
import 'package:tawdaw/models/user_login_model.dart';

import '../../../../Repositories/auth_repository.dart';
import '../../../../Repositories/brand_repository.dart';
import '../../../../models/marks.dart';
import '../../../../services/auth_service.dart';
import '../../../../utils/utils.dart';

class BrandController extends GetxController {
  final Rx<User> currentUser = Get.find<AuthService>().user;
  late GetStorage _box;

  @override
  void onInit() {
    super.onInit();
    // scrollController.addListener(scrollListener);
    getConfirmedBrands();
  }

  BrandController() {
    brandRepository = BrandRepository();
        _box =  GetStorage();

  }
  final scrollController = ScrollController();

  var isLoading = false.obs;
  // var allBrandList = [].obs;
  var allBrandListByPage = [].obs;
  var page = 1.obs;
  AuthRepository? authRepository;
  BrandRepository? brandRepository;

 
  void getConfirmedBrands() async {
    isLoading(true);

    try {
      var fechedBrandList =
          await brandRepository!.getConfirmedBrands();
      allBrandListByPage.addAll(fechedBrandList!);
      page++;
      if(fechedBrandList.isEmpty){
        page--;
      }
      Get.log(page.value.toString());

    }  finally {
      isLoading(false);
    }
  }

  // void getConfirmedBrands() async {
  //   isLoading(true);

  //   try {

  //   if (_box.hasData('brandsList')) {
  //     allBrandList = await _box.read('brandsList');
     
  //   } else {
  //     List<Brands>? fechedBrandList =
  //         await brandRepository!.getConfirmedBrands(page.value);
  //     allBrandList.addAll(fechedBrandList!);
  //   }
      
  //   } catch (e) {
  //     Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
  //   } finally {
  //     isLoading(false);
  //   }
  // }
}
