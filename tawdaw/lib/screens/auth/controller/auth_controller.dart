import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawdaw/Values/AppTheme.dart';
import 'package:tawdaw/models/user_login_model.dart';
import '../../../Repositories/auth_repository.dart';
import '../../../Routes/app_routes.dart';
import '../../../Values/Dimens.dart';
import '../../../models/User.dart';
import '../../../services/auth_service.dart';
import '../../../utils/utils.dart';

class AuthController extends GetxController {
  // @override
  // void onInit() {
  //   // TODO: implement initState
  //   super.onInit();
  //   checkConnectedUser();
  // }

  AuthController() {
    authRepository = AuthRepository();
    box = GetStorage();
    pageViewController = PageController(
      initialPage: 0,
    );
  }

  void gotoForgotPassword() {
    Get.toNamed(Routes.FORGOT_PASSWORD);
  }

  void goToHome() {
    Get.offAndToNamed(Routes.HOME);
  }

  TextEditingController controllerPassword = TextEditingController(),
      controllerEmail = TextEditingController();
  GetStorage? box;
  var isLoading = false.obs;
  var hidePassword = true.obs;
  AuthRepository? authRepository;
  PageController? pageViewController;
  final loginFormKey = GlobalKey<FormState>().obs;
  final signUpFormKey = GlobalKey<FormState>().obs;
  final editFormKey = GlobalKey<FormState>().obs;

  // RoleRepository? roleRepository;
  // List<Booking> list = [];
  final Rx<User> currentUser = Get.find<AuthService>().user;

  final TextEditingController textEditingController = TextEditingController();
  var isConnected = false;
  String initialLink = "";
  var connectionState = 1.obs;
  var nameAgencyTextController = TextEditingController();
  String? textErrorNameAgency;
  FocusNode nameAgencyFocusNode = FocusNode();
  var lastNameGerantTextController = TextEditingController();
  String? textErrorLastNameGerant;
  FocusNode lastNameGerantFocusNode = FocusNode();
  var nameGerantTextController = TextEditingController();
  String? textErrorNameGerant;
  FocusNode nameGerantFocusNode = FocusNode();
  var mailGerantTextController = TextEditingController();
  String? textErrorMailGerant;
  FocusNode mailGerantFocusNode = FocusNode();
  var phoneTextController = TextEditingController();
  String? textErrorPhone;
  FocusNode phoneFocusNode = FocusNode();
  var numVehiculeTextController = TextEditingController();
  String? textErrorNumVehicule;
  FocusNode numVehiculeFocusNode = FocusNode();
  var addressTextController = TextEditingController();
  String? textErrorAddress;
  FocusNode addressFocusNode = FocusNode();
  String zipCodeSelect = "";
  var cityTextController = TextEditingController();
  String? textErrorCity;
  FocusNode cityFocusNode = FocusNode();
  String citySelect = "marrakech";
  var codePostTextController = TextEditingController();
  String? textErrorCodePost;
  FocusNode codePostFocusNode = FocusNode();
  var etatTextController = TextEditingController();
  String? textErrorEtat;
  FocusNode etatFocusNode = FocusNode();
  var kBisTextController = TextEditingController();
  String? textErrorKBis;
  FocusNode kBisFocusNode = FocusNode();
  String? directoryPath;
  String? extension;
  var loadingPath = false.obs;
  final bool multiPick = false;
  List<String> listCity = [];
  bool checkValue = false;
  TextStyle defaultStyle = const TextStyle(
      color: Colors.black,
      fontSize: Dimens.text_size_medium,
      fontFamily: AppTheme.fontCircularStdMedium);
  TextStyle linkStyle = const TextStyle(
      color: AppTheme.blue,
      fontSize: Dimens.text_size_medium,
      fontFamily: AppTheme.fontCircularStdMedium);

  final formKey = GlobalKey<FormState>();
  final authService = Get.find<AuthService>();

  var nameTextController = TextEditingController();
  FocusNode emailFocusNode = FocusNode();
  FocusNode pwdFocusNode = FocusNode();
  String? textErrorEmail;
  String? textErrorPwd;
  var accepted = false.obs;
  bool showPageView = true;
  bool isFocusPwd = false;
  bool check = false;
  Color labelEmail = AppTheme.hint_text;
  Color labelPassword = AppTheme.hint_text;

  static const kDuration = Duration(milliseconds: 300);
  static const kCurve = Curves.ease;

  var page = 0.obs;
  var dmgFile = "".obs;

  final ImagePicker _picker = ImagePicker();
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
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    Get.focusScope?.unfocus();
    if (loginFormKey.value.currentState!.validate()) {
      loginFormKey.value.currentState!.save();
      isLoading(true);

      try {
      

        currentUser.value = await authRepository!.login(email, password);
      } finally {
        isLoading(false);
      }
    }
  }

  void addUser(name, phone) async {
    Get.focusScope?.unfocus();
    if (signUpFormKey.value.currentState!.validate()) {
      signUpFormKey.value.currentState!.save();
      isLoading(true);

      try {
        await authRepository!.addUser(name, phone);
      } catch (e) {
        Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
      } finally {
        isLoading(false);
      }
    }
  }

  showImagePicker(ImageSource source, String name) async {
    Get.back(result: name);
    // ignore : invalid_use_of_visible_for_testing_member
    final XFile? image = await _picker.pickImage(
      source: source,
      maxWidth: 200.0,
      maxHeight: 200,
    );

    List<int> imageBytes = await image!.readAsBytes();
    String base64String = base64Encode(imageBytes);
    Get.log(image.toString());
    try {
      isLoading(true);

      var fetchedImage = await authRepository!.changeIageUser(base64String);

      if (fetchedImage == 200) {
        try {
          isLoading(true);
          authService.user.value.userData = await authRepository!.getUserInfo();
        } finally {
          isLoading(false);
        }
      }
    } finally {
      isLoading(false);
    }

    // dmgFile.value = "$fetchedImage";
    // Get.log(dmgFile.value.toString());
    // Get.log(fetchedImage.filename.toString());
  }

  managePicker() {
    Utils.showBottomSheet(Get.context!, 'Camera', 'Galerie', 'Cancel', () {
      showImagePicker(ImageSource.camera, 'Camera');
    }, () {
      showImagePicker(ImageSource.gallery, 'Galerie');
    });
  }

  void editProfile(UserModel user) async {
    //  Get.focusScope?.unfocus();
    //   Get.focusScope?.nextFocus();
    //  editFormKey.value.currentState!.save();

    try {
      isLoading(true);
// Get.focusScope?.unfocus();
      var fetchedStatusCode = await authRepository!.editUser(user);

      if (fetchedStatusCode == 200) {
        Get.back();

        try {
          isLoading(true);
          authService.user.value.userData = await authRepository!.getUserInfo();
        } finally {
          isLoading(false);
        }
      }
    } catch (e) {
      Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
    } finally {
      isLoading(false);
    }
  }

  void logout() {
    try {
      isLoading(true);

      authRepository!.logout();
    } catch (e) {
      Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
    } finally {
      isLoading(false);
    }
  }
}
