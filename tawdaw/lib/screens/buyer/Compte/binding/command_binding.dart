import 'package:get/get.dart';

import '../controller/command_controller.dart';

class CommandBinding extends Bindings {
  @override
  void dependencies() {
   
    
    Get.lazyPut<CommandController>(
      () => CommandController(),
    );
  }
}
