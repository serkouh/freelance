import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:tawdaw/utils/assets.dart';
import '../../../../../../utils/colors.dart';
import '../../../../../../utils/size.dart';
import '../../../../../../widgets/spaces.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'package:url_launcher/url_launcher.dart';
import '../../../../Routes/app_routes.dart';
import '../../controller/auth_controller.dart';
import '../../widgets/auth_appbar.dart';
import '../../widgets/custom_auth_input.dart';
import '../../widgets/custom_button.dart';

class RegisterScreen extends GetView<AuthController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Obx(() {
      return Form(
        key: controller.signUpFormKey.value,
        child: SingleChildScrollView(
          child: Container(
            color: Theme.of(context).primaryColor,
            height: height,
            child: Stack(
              children: [
                AuthAppBar(
                  title: "Registration",
                ),
                Container(
                  alignment: Alignment.center,
                  margin: EdgeInsets.only(top: height / 6),
                  decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      )),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // kSpaceVert20,
                        Image.asset(logo, width: 180),

                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Fill in the boxes with your personal information.'
                                .tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w500,
                              fontSize: 12.0,
                              color: Theme.of(context).iconTheme.color,
                            ),
                          ),
                        ),
                        kSpaceVert20,
                        CustomAuthInput(
                          textEditingController: controller.nameTextController,
                          label: "Name".tr,
                          hintText: "Veuillez saisir votre nom…".tr,
                          labelColor: Colors.white,
                          validator: (input) => (input!.isEmpty)
                              ? "Should be valid name".tr
                              : null,
                        ),
                        kSpaceVert20,
                        CustomAuthInput(
                          keyboardType: TextInputType.phone,
                          textEditingController: controller.phoneTextController,
                          label: "Phone".tr,
                          hintText: "Veuillez saisir votre numéro…".tr,
                          labelColor: Colors.white,
                          validator: (input) => (input!.length < 10)
                              ? "Should be more than 10".tr
                              : null,
                        ),
                        kSpaceVert10,
                        TextButton(
                          onPressed: () {
                            Get.offNamed(Routes.LOGIN);
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Already have an account'.tr + " ?  ",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Login'.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color.fromARGB(255, 20, 168, 194),
                                ),
                              ),
                            ],
                          ),
                        ),
                        //   kSpaceVert10,
                        controller.isLoading.value
                            ? Center(
                                child: LoadingAnimationWidget.flickr(
                                  leftDotColor:
                                      const Color.fromARGB(255, 20, 168, 194),
                                  rightDotColor: MyColors.whitePink,
                                  size: height * 0.05,
                                ),
                              )
                            : Container(
                                child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  Container(
                                      width: 180,
                                      child: CustomButton(
                                          fontSize: 17,
                                          value: "Register".tr,
                                          color: const Color.fromARGB(
                                              255, 237, 81, 7),
                                          height: 50,
                                          onclick: () async {
                                            /*  Fluttertoast.showToast(
                                              msg: 'I\'m clicked',
                                              toastLength: Toast.LENGTH_SHORT,
                                              gravity: ToastGravity.BOTTOM,
                                              timeInSecForIosWeb: 1,
                                              backgroundColor: Colors.grey,
                                              textColor: Colors.white,
                                              fontSize: 16.0,
                                            );*/
                                            controller.addUser(
                                                controller
                                                    .nameTextController.text,
                                                controller
                                                    .phoneTextController.text);
                                          })),
                                  Container(
                                      width: 180,
                                      child: CustomButton(
                                          fontSize: 17,
                                          value: "Guest login".tr,
                                          color: Colors.grey,
                                          height: 50,
                                          onclick: () async {
                                            Get.offAndToNamed(Routes.HOME);
                                          })),
                                ],
                              )),
                        kSpaceHor15,
                        TextButton(
                          onPressed: () {
                            _launchPhoneApp('tel:+212620652006');
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Having trouble creating an account'.tr + " ?",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Call us now'.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color.fromARGB(255, 20, 168, 194),
                                ),
                              ),
                            ],
                          ),
                        ),

                        kSpaceVert50,
                      ]),
                ),
              ],
            ),
          ),
        ),
      );
    }));
  }

  void _launchPhoneApp(String phoneNumber) async {
    try {
      await launchUrl(Uri.parse(phoneNumber));
    } catch (r) {
      print(r);
    }
  }
}
