import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawdaw/screens/buyer/bottom_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../../utils/colors.dart';
import '../../../../../../utils/size.dart';
import '../../../../../../widgets/spaces.dart';
import '../../../../routes/app_routes.dart';
import '../../../../services/TranslationService.dart';
import '../../../../utils/assets.dart';
import '../../../buyer/Languages/controller/languages_controller.dart';
import '../../controller/auth_controller.dart';
import '../register/register_card.dart';
import '../../widgets/custom_auth_input.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_rich_text.dart';

class LoginScreen extends GetView<AuthController> {
  // final LanguageController languageController = Get.put(LanguageController());
  @override
  Widget build(BuildContext context) {
    void sendPictureToWhatsApp(BuildContext context, String textForget) async {
      // Replace 'your_message_here' with your desired message

      // Replace 'your_image_url_here' with the URL of the image you want to send
      // String imageUrl =
      //  product.media!.isEmpty ? "" :   product.media![0].originalUrl!;

      String phoneNumber = '+212620652006';
// final String encodedImageUrl = Uri.encodeComponent(imageUrl);
//  final imageUrl = Uri.encodeFull("https://example.com/your-image-url.jpg");
      final text = Uri.encodeFull("$textForget");
      // final imageUrl = Uri.encodeComponent("${product.media!.isEmpty ? "" :   product.media![0].originalUrl!}");
      // final whatsappUrl = "https://wa.me/$phoneNumber/?text=$text";

      // Construct the WhatsApp share URL
      String whatsappUrl = "whatsapp://send?phone=$phoneNumber&text=$text";

      //  'whatsapp://send?phone=$phoneNumber&text=$message&mediaUrl=$imageUrl';

      // Check if the WhatsApp app is installed
      try {
        await launchUrl(Uri.parse(whatsappUrl));
      } catch (r) {
        print(r);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("WhatsApp n'est pas installé sur votre appareil.".tr),
          ),
        );
      }
    }

    void _launchPhoneApp(String phoneNumber) async {
      try {
        await launchUrl(Uri.parse(phoneNumber));
      } catch (r) {
        print(r);
      }
    }

    return Scaffold(
        backgroundColor: Colors.white,
        body: Obx(() {
          return Form(
            key: controller.loginFormKey.value,
            child: Container(
              height: double.infinity,
              color: Theme.of(context).primaryColor,
              child: Stack(
                children: [
                  Container(
                    height: height / 4,
                    alignment: Alignment.center,
                    child: Text(
                      'Happy to see you again!'.tr,
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        fontSize: 30.0,
                        color: const Color.fromARGB(255, 255, 255, 255),
                      ),
                    ),
                  ),
                  Container(
                    height: double.infinity,
                    margin: EdgeInsets.only(top: height / 6),
                    decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        )),
                    child: SingleChildScrollView(
                      child: Column(children: [
                        Image.asset(logo, width: 100),
                        Text(
                          'Login'.tr,
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                            fontSize: 25.0,
                            color: Theme.of(context).focusColor,
                          ),
                        ),
                        kSpaceVert10,
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            'Enter your Email and password to access your account.'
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
                        kSpaceVert30,
                        CustomAuthInput(
                          textEditingController: controller.controllerEmail,
                          hintText: "Veuillez saisir votre numéro…".tr,
                          label: "Phone".tr,
                          labelColor: Colors.white,
                          validator: (input) => (input!.length < 10)
                              ? "Should be valid number phone".tr
                              : null,
                        ),
                        // CustomAuthInput(
                        //   controller: controller.controllerEmail,
                        //   label: "Utilisateur",
                        //   labelColor: Colors.white,
                        // ),
                        kSpaceVert20,
                        CustomAuthInput(
                          textEditingController: controller.controllerPassword,
                          label: "Password".tr,
                          labelColor: Colors.white,
                          validator: (input) => (input!.length < 6)
                              ? "Should be more than 10".tr
                              : null,
                          suffixIcon: IconButton(
                            onPressed: () {
                              controller.hidePassword.value =
                                  !controller.hidePassword.value;
                            },
                            icon: Icon(
                              !controller.hidePassword.value
                                  ? Icons.remove_red_eye_outlined
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        // CustomAuthInput(
                        //   controller: controller.controllerPassword,
                        //   label: "Mot de passe",
                        //   labelColor: Colors.white,
                        //   suffixIcon: const Icon(
                        //     Icons.remove_red_eye_outlined,
                        //   ),
                        // ),
                        // CustomRichText(
                        //   value: "Mot de passe oublié?",
                        //   textSpan: " Click here",
                        //   textColor:
                        //       Theme.of(context).textTheme.headline1!.color,
                        //   textSpanColor: const Color.fromARGB(255, 234, 205, 240),
                        // ),
                        Container(
                          width: 5000,
                          alignment: Alignment.topRight,
                          child: TextButton(
                            onPressed: () {
                              sendPictureToWhatsApp(
                                  context,
                                  "Bonjour, j'ai oublié le mot de passe. Merci de m'envoyer un nouveau mot de passe."
                                      .tr);
                            },
                            child: Text(
                              "Forgot your password?".tr,
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                fontFamily: "Poppins",
                                color: Theme.of(context)
                                    .textTheme
                                    .headline1!
                                    .color,
                              ),
                            ),
                          ),
                        ),
                        kSpaceVert20,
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
                                          value: "Login".tr,
                                          color: const Color.fromARGB(
                                              255, 237, 81, 7),
                                          height: 50,
                                          onclick: () async {
                                            print(controller
                                                .controllerEmail.text);
                                            print(controller
                                                .controllerPassword.text);

                                            controller.login(
                                                controller.controllerEmail.text,
                                                controller
                                                    .controllerPassword.text);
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
                        kSpaceVert5,

                        CustomRichText(
                            fontSize: 16,
                            value: "Vous n'avait pas de compte ?".tr,
                            textSpan: "Créer un compte".tr,
                            textColor:
                                Theme.of(context).textTheme.headline1!.color,
                            textSpanColor: MyColors.blue,
                            onclick: () async {
                              // controller.formKey.currentState!.reset();
                              controller.controllerEmail.clear();
                              controller.controllerPassword.clear();
                              Get.toNamed(Routes.REGISTER);
                            }),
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

                        // Container(
                        //   margin: const EdgeInsets.symmetric(horizontal: 100),
                        //   child: CustomButton(
                        //       fontSize: 17,
                        //       value: "Register".tr,
                        //       color: Color.fromARGB(255, 255, 157, 111),
                        //       height: 50,
                        //       onclick: () async {
                        //         Get.toNamed(Routes.REGISTER);

                        //         // ignore: use_build_context_synchronously
                        //         // FocusScope.of(context).requestFocus(FocusNode());
                        //       }),
                        // ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          );
        }));
  }
}
