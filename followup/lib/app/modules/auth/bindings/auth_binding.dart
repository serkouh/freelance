import 'package:followup/app/modules/Languages/controller/languages_controller.dart';
import 'package:followup/app/services/TranslationService.dart';
import 'package:get/get.dart';
import 'package:followup/app/services/auth_service.dart';

import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {

  @override
  void dependencies() {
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
