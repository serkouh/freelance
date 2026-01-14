import 'package:followup/app/modules/Languages/controller/languages_controller.dart';
import 'package:followup/app/modules/Languages/view/language_screen.dart';
import 'package:followup/app/modules/auth/widgets/custom_button.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/app/services/TranslationService.dart';
import 'package:followup/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../utils/assets.dart';
import '../../../../../utils/colors.dart';
import '../../../../../utils/size.dart';
import '../../../../../widgets/spaces.dart';


class LangueScreen extends GetView<LanguageController> {
  const LangueScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          alignment: Alignment.center,
          height: height,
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
              const ChooseLanguage(),
              Container(
                width: width,
                alignment: Alignment.center,
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  crossAxisSpacing: 4.0,
                  mainAxisSpacing: 8.0,
                  children: List.generate(
                    3,
                    (int index) => LangOptionCard(
                      controller: controller,
                      index: index,
                    ),
                  ),
                ),
              ),
              controller.loading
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
                          Get.toNamed(Routes.REGISTER);
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class LangOptionCard extends StatelessWidget {
  final LanguageController controller;
  final int index;
  const LangOptionCard({
    Key? key,
    required this.controller,
    required this.index,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: StatefulBuilder(builder: (context, setState) {
        return InkWell(
          onTap: () async {
            setState(() {
              controller.selectedLanguage = index;

              if (controller.selectedLanguage == 0) {
                controller.translationService = Locale("fr");
              } else {
                controller.translationService = Locale("ar");
              }

              TranslationService().changeLanguageCode(controller.languages[index]["local"]);
            });
          },
          child: Container(
            alignment: Alignment.center,
            margin: const EdgeInsets.only(left: 10, right: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: width * 0.40,
                  width: width * 0.40,
                  decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(10)),
                      color: controller.selectedLanguage == index ? MyColors.blue : const Color.fromARGB(255, 234, 235, 238),
                      border: Border.all(color: Colors.transparent, width: 1)),
                  child: Stack(
                    children: [
                      Center(
                        child: Image(
                          width: 100,
                          image: AssetImage(
                            controller.languages[index]["image"],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "${controller.languages[index]["name"]}".tr,
                  style: Style.regularLightBodyText.copyWith(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w300,
                    color: controller.selectedLanguage == index ? MyColors.blue : Color.fromARGB(255, 185, 186, 189),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
