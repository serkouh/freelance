import 'package:get/get.dart';
import 'package:tawdaw/screens/auth/controller/auth_controller.dart';

import '../../Categories/controller/categories_controller.dart';
import '../../Compte/controller/command_controller.dart';
import '../../Compte/controller/compt_controller.dart';
import '../../Languages/controller/languages_controller.dart';
import '../../Products/controller/Product_controller.dart';
import '../../cart/controller/cart_controller.dart';
import '../controller/brand_controller.dart';
import '../controller/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoriesController>(
      () => CategoriesController(),
    );
    Get.lazyPut<CartController>(
      () => CartController(),
    );
     Get.lazyPut<HomeController>(
      () => HomeController(),
    );
     Get.lazyPut<BrandController>(
      () => BrandController(),
    );
     Get.lazyPut<CompteController>(
      () => CompteController(),
    );
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
    

    Get.lazyPut<ProductsController>(
      () => ProductsController(),);
      
       Get.lazyPut<LanguageController>(
      () => LanguageController(),);
  }
}
