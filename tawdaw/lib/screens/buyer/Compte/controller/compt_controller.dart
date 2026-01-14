import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:tawdaw/models/Categories.dart';
import 'package:tawdaw/utils/assets.dart';

import '../../../../Provider/command_provider.dart';
import '../../../../Repositories/commands_repository.dart';
import '../../../../models/cart.dart';
import '../../../../models/souCategories.dart';
import '../../../../utils/utils.dart';
import '../../Products/controller/Product_controller.dart';

class CompteController extends GetxController {
  final ProductsController productsController = Get.find();
 
 @override
  void onInit() {
    super.onInit();
      productsController.page.value = 1;
    productsController.getFavoriteProducts(productsController.page.value);
  }

   CompteController() {
    cmdRepository = CmdRepository();

    
  }
  var persistentTabController = PersistentTabController().obs;

  CmdRepository? cmdRepository;

 }
