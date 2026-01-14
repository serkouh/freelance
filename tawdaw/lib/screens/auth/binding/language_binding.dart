import 'package:get/get.dart';
import 'package:tawdaw/services/auth_service.dart';

import '../../../services/TranslationService.dart';
import '../../buyer/Languages/controller/languages_controller.dart';
import '../controller/auth_controller.dart';

class LanguageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(
      () => AuthController(),
    );
    Get.lazyPut<LanguageController>(
      () => LanguageController(),

      
    );Get.lazyPut<TranslationService>(
      () => TranslationService(),

      
    );
  
  }
}
