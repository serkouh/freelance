import 'package:get/get.dart';
import 'package:tawdaw/services/auth_service.dart';

import '../controller/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
    Get.lazyPut<AuthService>(
      () => AuthService(),
    );
  
  }
}
