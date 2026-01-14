import 'package:followup/app/modules/Languages/controller/languages_controller.dart';
import 'package:followup/app/modules/auth/controllers/auth_controller.dart';
import 'package:followup/app/modules/operation/controllers/operation_controller.dart';
import 'package:followup/app/services/TranslationService.dart';
import 'package:followup/app/services/auth_service.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(),
    );
    Get.lazyPut<OperationController>(
      () => OperationController(),
    );

    Get.lazyPut<AuthController>(
      () => AuthController(),
    );

    Get.lazyPut<AuthService>(
      () => AuthService(),
    );

    Get.lazyPut<LanguageController>(
      () => LanguageController(),
    );

    Get.lazyPut<TranslationService>(
      () => TranslationService(),
    );
  }
}
