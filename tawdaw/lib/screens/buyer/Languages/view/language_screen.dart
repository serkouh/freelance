import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tawdaw/screens/buyer/Messages/view/requests_screen.dart';
import 'package:tawdaw/services/TranslationService.dart';

import '../controller/languages_controller.dart';
import '../../../../utils/assets.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/size.dart';
import '../../../../utils/styles.dart';
import '../../../../widgets/app_bar.dart';
import '../../../../widgets/spaces.dart';
import '../../../../widgets/tawdawappbar.dart';

class LanguagesScreen extends GetView<LanguageController> {
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Theme.of(context).backgroundColor,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                        padding:
                            const EdgeInsets.only(top: 20, left: 20, right: 20),
                        child: TawDawAppBar()),
                    kSpaceVert20,
                    ChooseLanguage(),
                    kSpaceVert20,
                    LanguageBuilder(),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}

class ChooseLanguage extends StatelessWidget {
  ChooseLanguage({
    key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        alignment: Alignment.centerLeft,
        width: MediaQuery.of(context).size.width,
        margin: const EdgeInsets.only(top: 20, left: 20, right: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              alignment: Alignment.topLeft,
              child: Text(
                "Choose language".tr + ":",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w500,
                  fontSize: 19.0,
                  color: Theme.of(context).textTheme.headline1!.color,
                  //  fontSize: 15,
                ),
              ),
            ),
          ],
        ));
  }
}

class LanguageBuilder extends GetView<LanguageController> {
  @override
  Widget build(BuildContext context) {
    return Container(
        width: width,
        height: height * 0.38,
        alignment: Alignment.center,
        child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 4.0,
            mainAxisSpacing: 8.0,
            children: List.generate(controller.languages.length, (index) {
              return Center(
                child: StatefulBuilder(builder: (context, setState) {
                  return InkWell(
                    onTap: () {
                      setState(() {
                        controller.selectedLanguage = index;

                        if (controller.selectedLanguage == 0) {
                          controller.translationService = Locale("fr");
                        } else {
                          controller.translationService = Locale("ar");
                        }
                        Get.log(controller.translationService.toString());
                        Get.log(controller.selectedLanguage.toString());
                        // controller.translationService ;
                        TranslationService().changeLanguageCode(
                            controller.languages[index]["local"]);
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
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(10)),
                                color: controller.selectedLanguage == index
                                    ? MyColors.blue
                                    : const Color.fromARGB(255, 234, 235, 238),
                                border: Border.all(
                                    color: Colors.transparent, width: 1)),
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
                              color: controller.selectedLanguage == index
                                  ? MyColors.blue
                                  : Color.fromARGB(255, 185, 186, 189),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            })));
  }
}
