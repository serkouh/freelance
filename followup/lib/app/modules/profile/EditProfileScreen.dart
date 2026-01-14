import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/widgets.dart';
import 'package:followup/Values/Dimens.dart';
import 'package:followup/app/Constants/constants.dart';
import 'package:followup/app/modules/Languages/controller/languages_controller.dart';
import 'package:followup/app/modules/Languages/view/language_screen.dart';
import 'package:followup/app/modules/auth/controllers/auth_controller.dart';
import 'package:followup/app/modules/auth/widgets/custom_auth_input.dart';
import 'package:followup/app/modules/profile/local-widgets/user_profile_picture.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/app/services/auth_service.dart';
import 'package:followup/widgets/spaces.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../Values/AppTheme.dart';
import '../../../../../utils/colors.dart';
import '../../../../../utils/size.dart';
import '../../../../../widgets/reusableButton.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthController authController = Get.put(AuthController());
  final LanguageController languageController = Get.find<LanguageController>();
  var authService = Get.find<AuthService>().user.value;
  final editFormKey = GlobalKey<FormState>().obs;

  late TextEditingController controllerMatricule;
  late TextEditingController controllerEmail;
  late TextEditingController controllerName;
  late TextEditingController controllerType;
  String? userProfilePictureUrl;

  final formkey = GlobalKey<FormState>();

  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey<ScaffoldMessengerState>();

  bool isLoading = false;

  // EditProfileScreen() {
  //   controllerEmail.text = authService.user!.email.toString();
  //   controllerName.text = authService.user!.name.toString();
  //   controllerMatricule.text = authService.user!.matricule.toString();
  // }

  @override
  void initState() {
    super.initState();

    controllerMatricule = TextEditingController();
    controllerEmail = TextEditingController();
    controllerName = TextEditingController();
    controllerType = TextEditingController();

    controllerEmail.text = authService.user!.email.toString();
    controllerName.text = authService.user!.name.toString();
    controllerMatricule.text = authService.user!.matricule.toString();
    userProfilePictureUrl = authService.user!.image;
  }

  @override
  void dispose() {
    controllerMatricule.dispose();
    controllerEmail.dispose();
    controllerName.dispose();
    controllerType.dispose();
    super.dispose();
  }

  void _handleAccountDeletion() async {
    final isAccountDeleted = await showDialog<bool>(
      barrierDismissible: true,
      context: Get.context!,
      builder: (context) {
        return Container(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(
                left: Dimens.space_8px,
                right: Dimens.space_8px,
              ),
              child: Card(
                elevation: 0,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.all(Dimens.space_20px),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Center(
                              child: Text(
                                "Account deletion".tr,
                                style: TextStyle(
                                  color: Color.fromARGB(255, 112, 111, 111),
                                  fontFamily: AppTheme.fontPoppinsMedium,
                                  fontSize: Dimens.text_size_mediumx,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: 10,
                            right: 5,
                            left: 5,
                          ),
                          child: Text(
                            "Please note that this action is irreversible.".tr,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black,
                              fontFamily: AppTheme.fontPoppinsMedium,
                              fontSize: Dimens.text_size_mediumx,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Row(
                        children: [
                          Expanded(
                            child: ReusableButton(
                              title: 'Cancel'.tr,
                              color: Theme.of(context).primaryColor,
                              onPress: () => Get.back(),
                            ),
                          ),
                          const SizedBox(width: 15.0),
                          Expanded(
                            child: ReusableButton(
                              title: 'Delete'.tr,
                              color: Colors.red,
                              onPress: () async {
                                try {
                                  // final logoutSuccessful = await authController.logout();
                                  //TODO: handle account deletion
                                  // Get.back(result: logoutSuccessful);
                                } catch (e) {
                                  Get.back(result: false);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    // if (isAccountDeleted == true) {
    //   const snackBar = SnackBar(
    //     backgroundColor: Colors.green,
    //     content: Text("---"),
    //   );

    //   ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
    //   Get.offAllNamed(Routes.AUTH);
    // } else if (isAccountDeleted == false) {
    //   const snackBar = SnackBar(
    //     backgroundColor: Colors.red,
    //     content: Text("La suppression a échoué. Veuillez réessayer."),
    //   );

    //   ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
    // }
  }

  void _handleLogout() async {
    final isLoggedOut = await showDialog<bool>(
      barrierDismissible: true,
      context: Get.context!,
      builder: (context) {
        return Container(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(
                left: Dimens.space_8px,
                right: Dimens.space_8px,
              ),
              child: Card(
                elevation: 0,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.all(Dimens.space_20px),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Center(
                              child: Text(
                                "Log out".tr,
                                style: const TextStyle(color: Color.fromARGB(255, 112, 111, 111), fontFamily: AppTheme.fontPoppinsMedium, fontSize: Dimens.text_size_mediumx),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: 10,
                            right: 5,
                            left: 5,
                          ),
                          child: Text(
                            "You can always reconnect.".tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black,
                              fontFamily: AppTheme.fontPoppinsMedium,
                              fontSize: Dimens.text_size_mediumx,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Row(
                        children: [
                          Expanded(
                            child: ReusableButton(
                              title: 'Cancel'.tr,
                              color: Theme.of(context).primaryColor,
                              onPress: () => Get.back(),
                            ),
                          ),
                          const SizedBox(width: 15.0),
                          Expanded(
                            child: ReusableButton(
                              title: 'Log out'.tr,
                              color: Theme.of(context).primaryColor,
                              onPress: () async {
                                try {
                                  final logoutSuccessful = await authController.logout();
                                  Get.back(result: logoutSuccessful);
                                } catch (e) {
                                  Get.back(result: false);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (isLoggedOut == true) {
      const snackBar = SnackBar(
        backgroundColor: Colors.green,
        content: Text("La déconnexion s'est effectuée avec succès."),
      );

      ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
      Get.offAllNamed(Routes.AUTH);
    } else if (isLoggedOut == false) {
      const snackBar = SnackBar(
        backgroundColor: Colors.red,
        content: Text("La déconnexion a échoué. Veuillez réessayer."),
      );

      ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(
          "Profile".tr,
          style: TextStyle(
            fontFamily: AppTheme.fontPoppinsMedium,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).iconTheme.color,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: editFormKey.value,
        child: SizedBox(
          height: double.infinity,
          width: Get.width,
          // color: const Color.fromARGB(255, 241, 241, 241),
          child: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(15),
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
              child: Column(
                children: [
                  UserProfilePicture(
                    profilePictureUrl: userProfilePictureUrl,
                    scaffoldKey: _scaffoldKey,
                  ),
                  kSpaceVert20,
                  ProfileItem(
                    icon: Icons.email,
                    label: 'Email'.tr,
                    textEditingController: controllerEmail,
                  ),
                  const SizedBox(height: 20),
                  ProfileItem(
                    icon: Icons.location_on,
                    label: 'Registration number'.tr,
                    textEditingController: controllerMatricule,
                  ),
                  const SizedBox(height: 20),
                  ProfileItem(
                    icon: Icons.person,
                    label: 'Name'.tr,
                    textEditingController: controllerName,
                  ),
                  kSpaceVert20,
                  /*  kSpaceVert20,
                        kSpaceVert20,
                        ChooseLanguage(),
                        kSpaceVert20,*/
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text("Your preferred language:".tr),
                    ],
                  ),
                  kSpaceVert5,
                  LanguageBuilder(),
                  kSpaceVert25,
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _handleLogout,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          // Round the button's corners
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16.0,
                          horizontal: 32.0,
                        ),
                      ),
                      child: Text(
                        "Log out".tr,
                        style: TextStyle(fontSize: 16.0), // Set text style
                      ),
                    ),
                  ),
                  const SizedBox(height: 15.0),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _handleAccountDeletion,
                      style: ElevatedButton.styleFrom(
                        side: const BorderSide(color: Colors.red, width: 2), // Add a red border
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 32.0), // Set padding
                      ),
                      child: Text(
                        "Delete my account".tr,
                        style: const TextStyle(fontSize: 16.0, color: Colors.white),
                      ),
                    ),
                  ),
                  kSpaceVert25,
                  /* isLoading
                            ? Center(
                                child: LoadingAnimationWidget.flickr(
                                  leftDotColor:
                                      const Color.fromARGB(255, 20, 168, 194),
                                  rightDotColor: MyColors.whitePink,
                                  size: height * 0.05,
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 60.0),
                                child: ReusableButton(
                                    title: 'Edit'.tr,
                                    onPress: () {
                                      setState(() {
                                        isLoading = !isLoading;
                                      });
                                    }),
                              ),*/
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController textEditingController;

  const ProfileItem({
    Key? key,
    required this.icon,
    required this.label,
    required this.textEditingController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(
        color: Color.fromARGB(255, 21, 42, 174),
        width: 1,
      ),
    );
    return TextField(
      enabled: false,
      controller: textEditingController,
      maxLines: 1,
      style: const TextStyle(color: AppTheme.text_color),
      decoration: InputDecoration(
        label: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.text_color,
            fontSize: 16,
          ),
        ),
        prefixIcon: Icon(
          icon,
          size: 30,
          color: const Color.fromARGB(255, 21, 42, 174),
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        focusedErrorBorder: border,
        disabledBorder: border,
        errorBorder: border,
      ),
    );
    // return Container(
    //   decoration: BoxDecoration(
    //     borderRadius: BorderRadius.circular(20),
    //     border: Border.all(color: Color.fromARGB(255, 21, 42, 174), width: 1),
    //   ),
    //   padding: EdgeInsets.all(10),
    //   child: Row(
    //     crossAxisAlignment: CrossAxisAlignment.start,
    //     children: [
    //       Icon(
    //         icon,
    //         size: 30,
    //         color: const Color.fromARGB(255, 21, 42, 174),
    //       ),
    //       SizedBox(width: 10),
    //       Column(
    //         crossAxisAlignment: CrossAxisAlignment.start,
    //         children: [
    //           Text(
    //             label,
    //             style: TextStyle(
    //               fontWeight: FontWeight.bold,
    //               fontSize: 16,
    //             ),
    //           ),
    //           SizedBox(height: 5),
    //           Text(
    //             value,
    //             style: TextStyle(
    //               fontSize: 14,
    //             ),
    //           ),
    //         ],
    //       ),
    //     ],
    //   ),
    // );
  }
}
