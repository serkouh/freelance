import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../auth/controller/auth_controller.dart';
import '../../Products/controller/Product_controller.dart';
import '../controller/command_controller.dart';

class ComptBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CommandController>(
      () => CommandController(),
    );
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
    Get.lazyPut<ProductsController>(
      () => ProductsController(),
    );Get.lazyPut<AuthService>(
      () => AuthService(),
    );
  }
}
