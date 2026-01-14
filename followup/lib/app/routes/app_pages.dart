import 'package:followup/app/modules/auth/controllers/auth_controller.dart';
import 'package:followup/app/modules/auth/views/LangueScreen.dart';
import 'package:followup/app/modules/auth/views/register/congrat_screen.dart';
import 'package:followup/app/modules/auth/views/register/register_card.dart';
import 'package:followup/app/modules/home/views/scaningPage.dart';
import 'package:followup/app/modules/homeActivities.dart';
import 'package:followup/app/modules/Languages/view/single_product_screen.dart';
import 'package:followup/app/modules/operation/views/single_movment_screen.dart';
import 'package:followup/app/modules/profile/EditProfileScreen.dart';
import 'package:get/get.dart';
import 'package:followup/app/modules/auth/views/SplashPage.dart';

import 'package:followup/app/modules/home/views/returnScreen.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/auth_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/home/views/sortieScreen.dart';
import '../modules/operation/bindings/operation_binding.dart';
import '../modules/operation/views/operation_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashPage(),
      binding: AuthBinding(),
      // middlewares: [AuthMiddleware(), SalonOwnerMiddleware()]
    ),
    GetPage(
      name: _Paths.HOME_ACTIVITY,
      page: () => HomeActivity(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.ReturnScreen,
      page: () => ReturnScreen(),
      binding: OperationBinding(),
    ),
    GetPage(
      name: _Paths.SortieScreen,
      page: () => SortieScreen(),
      binding: OperationBinding(),
    ),
    GetPage(
      name: _Paths.AUTH,
      page: () => const AuthView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => RegisterScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.OPERATION,
      page: () => OperationView(),
      binding: OperationBinding(),
    ),
    GetPage(
      name: _Paths.LANGUAGE,
      page: () => LangueScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.CONGRATE,
      page: () => CongratsScreen(),
    ),
    GetPage(
      name: _Paths.SCANNING_PAGE,
      page: () => ScanningPageView(),
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => EditProfileScreen(),
      binding: AuthBinding(),
    ),
    //!-----------------------------------------------------------
    
    GetPage(
      name: _Paths.SINGLE_PRODUCT,
      page: () => const SingleProductScreen(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: _Paths.SINGLE_MOVEMENT_PRODUCT,
      page: () => const SingleMovementScreen(),
      transition: Transition.downToUp,
    ),
  ];
}
