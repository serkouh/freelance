import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tawdaw/screens/auth/view/register/register_card.dart';
import 'package:tawdaw/screens/auth/widgets/custom_button.dart';
import 'package:tawdaw/screens/buyer/bottom_navigation_bar.dart';
import '../../../../../utils/assets.dart';
import '../../../../../utils/colors.dart';
import '../../../../../utils/size.dart';
import '../../../../../widgets/spaces.dart';
import '../../../routes/app_routes.dart';
import '../../../services/TranslationService.dart';
import '../../buyer/Languages/controller/languages_controller.dart';
import '../../../utils/styles.dart';
import '../../buyer/Languages/view/language_screen.dart';

class LangueScreen extends GetView<LanguageController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
      child: Container(
          alignment: Alignment.center,
          height: height,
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
              Image.asset(logo, width: 120),
              kSpaceHor20,
              ChooseLanguage(),
              Container(
                  width: width,
                  height: height * 0.38,
                  alignment: Alignment.center,
                  child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 4.0,
                      mainAxisSpacing: 8.0,
                      children: List.generate(2, (index) {
                        return Center(
                          child: StatefulBuilder(builder: (context, setState) {
                            return InkWell(
                              onTap: () async {
                                final SharedPreferences prefs =
                                    await SharedPreferences.getInstance();

                                setState(() {
                                  controller.selectedLanguage = index;

                                  if (controller.selectedLanguage == 0) {
                                    controller.translationService =
                                        Locale("fr");
                                    Get.toNamed(Routes.REGISTER);
                                  } else {
                                    controller.translationService =
                                        Locale("ar");
                                    Get.toNamed(Routes.REGISTER);
                                  }
                                  prefs.setBool("isFirstEnter", false);
                                  TranslationService().changeLanguageCode(
                                      controller.languages[index]["local"]);
                                });
                              },
                              child: Container(
                                alignment: Alignment.center,
                                margin:
                                    const EdgeInsets.only(left: 10, right: 10),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(20.0),
                                      height: width * 0.40,
                                      width: width * 0.40,
                                      decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(10)),
                                          color: controller.selectedLanguage ==
                                                  index
                                              ? MyColors.blue
                                              : const Color.fromARGB(
                                                  255, 234, 235, 238),
                                          border: Border.all(
                                              color: Colors.transparent,
                                              width: 1)),
                                      child: Stack(
                                        children: [
                                          Center(
                                              child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                                10), // Adjust the radius as needed
                                            child: Image(
                                              width: width * 0.35,
                                              image: AssetImage(
                                                controller.languages[index]
                                                    ["image"],
                                              ),
                                            ),
                                          )),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      "${controller.languages[index]["name"]}"
                                          .tr,
                                      style:
                                          Style.regularLightBodyText.copyWith(
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w300,
                                        color:
                                            controller.selectedLanguage == index
                                                ? MyColors.blue
                                                : Color.fromARGB(
                                                    255, 185, 186, 189),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        );
                      }))),
              // controller.loading
              //     ? Center(
              //         child: LoadingAnimationWidget.flickr(
              //           leftDotColor: const Color.fromARGB(255, 20, 168, 194),
              //           rightDotColor: MyColors.whitePink,
              //           size: height * 0.05,
              //         ),
              //       )
              //     : Container(
              //         margin: const EdgeInsets.symmetric(horizontal: 100),
              //         child: CustomButton(
              //             fontSize: 17,
              //             value: "Next".tr,
              //             color: const Color.fromARGB(255, 237, 81, 7),
              //             height: 50,
              //             onclick: () async {
              //               Get.toNamed(Routes.REGISTER);
              //             }),
              //       ),
            ],
          )),
    ));
  }
}
