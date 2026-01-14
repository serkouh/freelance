import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/generated/l10n.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:followup/app/modules/auth/widgets/custom_auth_input.dart';
import 'package:followup/app/modules/auth/widgets/custom_button.dart';
import 'package:followup/utils/assets.dart';
import 'package:followup/utils/colors.dart';
import 'package:followup/utils/size.dart';
import 'package:followup/widgets/spaces.dart';

import '../controllers/auth_controller.dart';

class AuthView extends GetView<AuthController> {
  const AuthView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Color.fromARGB(255, 255, 255, 255),
        height: height,
        child: Obx(
          () {
            return Form(
              key: controller.loginFormKey.value,
              child: SingleChildScrollView(
                child: Container(
                  height: height,
                  alignment: Alignment.center,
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
                      Container(
                        child: Image.asset(
                          logo_icon,
                          height: 80,
                        ),
                      ),
                      kSpaceVert30,
                      Text(
                        S.current.connexion,
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w500,
                          fontSize: 25.0,
                          color: Color.fromARGB(255, 6, 20, 91),
                        ),
                      ),
                      kSpaceVert10,
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          S.current.add_login_info.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                            fontSize: 12.0,
                            color: Theme.of(context).iconTheme.color,
                          ),
                        ),
                      ),
                      kSpaceVert30,
                      CustomAuthInput(
                        textEditingController: controller.controllerEmail,
                        label: S.current.matricule,
                        labelColor: Colors.white,
                        validator: (input) => (input!.isEmpty) ? S.current.error_blank : null,
                      ),
                      // CustomAuthInput(
                      //   controller: controller.controllerEmail,
                      //   label: "Utilisateur",
                      //   labelColor: Colors.white,
                      // ),
                      kSpaceVert20,
                      CustomAuthInput(
                        textEditingController: controller.controllerPassword,
                        label: S.current.hint_password,
                        labelColor: Colors.white,
                        validator: (input) => (input!.length < 6) ? S.current.error_blank : null,
                        suffixIcon: IconButton(
                          onPressed: () {
                            controller.hidePassword.value = !controller.hidePassword.value;
                          },
                          icon: Icon(
                            !controller.hidePassword.value ? Icons.remove_red_eye_outlined : Icons.visibility_off,
                          ),
                        ),
                      ),

                      kSpaceVert20,
                      kSpaceVert20,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Expanded(
                            child: Obx(() {
                              if (controller.isLoading.value) {
                                return Center(
                                  child: LoadingAnimationWidget.flickr(
                                    leftDotColor: const Color.fromARGB(255, 20, 168, 194),
                                    rightDotColor: MyColors.whitePink,
                                    size: height * 0.05,
                                  ),
                                );
                              }

                              return CustomButton(
                                fontSize: 17,
                                value: S.current.se_connect,
                                color: const Color.fromARGB(255, 6, 20, 91),
                                height: 50,
                                onclick: () async {
                                  // controller.goToHome();
                                  controller.login(
                                    controller.controllerEmail.text,
                                    controller.controllerPassword.text,
                                  );

                                  // ignore: use_build_context_synchronously
                                  // FocusScope.of(context).requestFocus(FocusNode());
                                },
                              );
                            }),
                          ),
                          Expanded(
                            child: CustomButton(
                              fontSize: 17,
                              value: "Registration".tr,
                              color: const Color(0xFF67BB60),
                              height: 50,
                              onclick: () async {
                                Get.toNamed(Routes.REGISTER);
                              },
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
