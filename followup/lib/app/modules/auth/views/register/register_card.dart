import 'package:followup/app/data/models/registerInfo.dart';
import 'package:followup/app/modules/auth/controllers/auth_controller.dart';
import 'package:followup/app/modules/auth/views/register/widget/auth_appbar.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get.dart';
import '../../../../../../utils/colors.dart';
import '../../../../../../utils/size.dart';
import '../../../../../../widgets/spaces.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../widgets/custom_auth_input.dart';
import '../../widgets/custom_button.dart';

class RegisterScreen extends GetView<AuthController> {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.put(AuthController());

    return Scaffold(
      body: Obx(
        () {
          return Form(
            key: controller.signUpFormKey.value,
            child: SingleChildScrollView(
              child: Container(
                color: Theme.of(context).primaryColor,
                height: height,
                child: Stack(
                  children: [
                    AuthAppBar(title: "Registration"),
                    Container(
                      alignment: Alignment.center,
                      margin: EdgeInsets.only(top: height / 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Fill in the boxes with your personal information.'.tr,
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
                            labelColor: Colors.white,
                            validator: (input) => (input!.isEmpty) ? "Should be valid name".tr : null,
                          ),
                          kSpaceVert20,
                          CustomAuthInput(
                            textEditingController: controller.emailTextController,
                            label: "Adresse Email professionnel".tr,
                            labelColor: Colors.white,
                            validator: (input) => (input!.isEmpty) ? "Should be valid email".tr : null,
                          ),
                          kSpaceVert20,
                          CustomAuthInput(
                            textEditingController: controller.companyNameTextController,
                            label: "Nom de société".tr,
                            labelColor: Colors.white,
                            validator: (input) => (input!.isEmpty) ? "Should be valid name".tr : null,
                          ),
                          kSpaceVert20,
                          CustomAuthInput(
                            keyboardType: TextInputType.phone,
                            textEditingController: controller.phoneTextController,
                            label: "Phone".tr,
                            labelColor: Colors.white,
                            validator: (input) => (input!.length < 10) ? "Should be more than 10".tr : null,
                          ),
                          kSpaceVert20,
                          // CustomAuthInput(
                          //   controller: controllerPassword,
                          //   label: "Ville",
                          //   labelColor: Colors.white,
                          // ),
                          kSpaceVert20,
                          controller.isLoading.value
                              ? Center(
                                  child: LoadingAnimationWidget.flickr(
                                    leftDotColor: const Color.fromARGB(255, 20, 168, 194),
                                    rightDotColor: MyColors.whitePink,
                                    size: height * 0.05,
                                  ),
                                )
                              : Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 100),
                                  child: CustomButton(
                                    fontSize: 17,
                                    value: "Next".tr,
                                    color: const Color.fromARGB(255, 6, 20, 91),
                                    height: 50,
                                    onclick: () async {
                                      controller.register(
                                        RegisterInfo(
                                          nom: controller.nameTextController.text,
                                          dateTimeDemande: DateTime.now().toString(),
                                          emailPro: controller.emailTextController.text,
                                          nomDeSociete: controller.companyNameTextController.text,
                                          phoneNumber: controller.phoneTextController.text,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                          TextButton(
                            onPressed: () {
                              Get.toNamed(Routes.AUTH);
                            },
                            child: Text(
                              "Already have an account?".tr,
                              style: const TextStyle(
                                color: Color.fromARGB(255, 6, 20, 91),
                                fontSize: 12.0,
                              ),
                            ),
                          ),
                          // kSpaceVert50,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
