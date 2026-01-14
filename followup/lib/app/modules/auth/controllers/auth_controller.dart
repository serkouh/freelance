import 'package:flutter/material.dart';
import 'package:followup/app/data/models/registerInfo.dart';
import 'package:get/get.dart';
import 'package:followup/app/modules/auth/providers/user_provider.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/app/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/models/user_model.dart';

class AuthController extends GetxController {
  //TODO: Implement AuthController

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  AuthController() {
    pageViewController = PageController(
      initialPage: 0,
    );

    userProvider = Get.put(UserProvider());
  }

  void goToHome() {
    Get.offAndToNamed(Routes.HOME_ACTIVITY);
  }

  TextEditingController controllerPassword = TextEditingController(text: "1234567"), controllerEmail = TextEditingController(text: "B1245"), phoneTextController = TextEditingController();
  var isLoading = false.obs;
  var hidePassword = true.obs;
  PageController? pageViewController;
  final loginFormKey = GlobalKey<FormState>().obs;
  final signUpFormKey = GlobalKey<FormState>().obs;
  UserProvider? userProvider;

  bool checkValue = false;

  final formKey = GlobalKey<FormState>();

  var nameTextController = TextEditingController();
  var emailTextController = TextEditingController();
  var companyNameTextController = TextEditingController();

  FocusNode emailFocusNode = FocusNode();
  FocusNode pwdFocusNode = FocusNode();
  String? textErrorEmail;
  String? textErrorPwd;
  var accepted = false.obs;
  bool showPageView = true;
  bool isFocusPwd = false;
  bool check = false;

  static const kDuration = Duration(milliseconds: 300);
  static const kCurve = Curves.ease;

  var page = 0.obs;
  var dmgFile = "".obs;

  late var currentPage = pageViewController?.page;

  void goToNextPage() {
    page.value++;

    pageViewController?.animateToPage(
      page.value,
      duration: kDuration,
      curve: kCurve,
    );
  }

  void login(email, password) async {
    Get.focusScope?.unfocus();
    if (loginFormKey.value.currentState!.validate()) {
      loginFormKey.value.currentState!.save();
      isLoading(true);

      try {
        Get.put(AuthService()).user.value = await userProvider!.userLogin(email, password);
      } finally {
        isLoading(false);
      }
    }
  }

  void register(RegisterInfo info) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    Get.focusScope?.unfocus();

    if (signUpFormKey.value.currentState!.validate()) {
      signUpFormKey.value.currentState!.save();
      isLoading(true);

      try {
        final response = await userProvider!.register(info);

        if (response.statusCode == 200) {
          var map = response.data;
          prefs.setBool("isFirstEnter", false);
          Get.offAndToNamed(Routes.CONGRATE);
        } else {
          var map = response.data;
          final snackBar = SnackBar(
            backgroundColor: Color.fromARGB(255, 207, 28, 5),
            content: Text(
              map["message"].toString(),
              style: TextStyle(color: Colors.white),
            ),
            action: SnackBarAction(
              label: '',
              onPressed: () {
                Get.focusScope?.unfocus();

                // Some code to undo the change.
              },
            ),
          );

          // Find the ScaffoldMessenger in the widget tree
          // and use it to show a SnackBar.
          ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        }
      } finally {
        isLoading(false);
      }
    }
  }

  Future<bool> logout() async {
    bool isSuccess = false;
    try {
      isSuccess = await userProvider!.logout();
    } catch (e) {
      return isSuccess;
    }
    return isSuccess;
  }

  Future<Map<String, dynamic>> uploadImageToServer(String base64Image) async {
    return await userProvider!.uploadImageToServer(base64Image);
  }
}
