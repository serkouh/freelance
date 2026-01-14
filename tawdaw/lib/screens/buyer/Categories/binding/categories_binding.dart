import 'package:get/get.dart';

import '../../Products/controller/Product_controller.dart';
import '../../cart/controller/cart_controller.dart';
import '../controller/categories_controller.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoriesController>(
      () => CategoriesController(),
    );
    Get.lazyPut<CartController>(
      () => CartController(),
    );

      Get.lazyPut<ProductsController>(
      () => ProductsController(),
    );
  }
}
