import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings redirect(String? route) {
    final authService = Get.find<AuthService>();
    Get.log(authService.isAuth.toString());
    if (!authService.isAuth) {
      return const RouteSettings(name: Routes.LOGIN);
    }
    // ignore: null_check_always_fails
    return null!;
  }
}
