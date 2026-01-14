import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';

import 'package:shimmer/shimmer.dart';
import 'package:tawdaw/screens/buyer/Compte/view/profile/EditProfileScreen.dart';
import 'package:tawdaw/utils/assets.dart';
import 'package:tawdaw/utils/size.dart';

import 'dart:math' as math;

import '../../../../../../Values/AppTheme.dart';
import '../../../../../../models/delivery.dart';
import '../../../../../../routes/app_routes.dart';
import '../../../../../../services/auth_service.dart';
import '../../../../../auth/controller/auth_controller.dart';
import '../../../controller/command_controller.dart';
import '../../../../../../widgets/spaces.dart';
import '../widget/Title.dart';
import '../widget/orderTitle.dart';
import '../widget/userInfo.dart';

class livrisonWidget extends GetView<CommandController> {
  livrisonWidget() {
    Get.put(AuthController());
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      child: SingleChildScrollView(
          child: Column(
        children: [
          ScreensTitle(
            title: "Choose a delivery method",
          ),
          Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(15),
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Color.fromARGB(255, 231, 227, 227),
                    spreadRadius: 4,
                    blurRadius: 7,
                    offset: Offset(1, 1),
                  )
                ],
                color: Color.fromARGB(235, 255, 255, 255),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
              child: Obx(() {
                if (controller.allBuyerDeliveryModeList.isEmpty ||
                    controller.isLoading.value) {
                  return Shimmer.fromColors(
                      baseColor: Color.fromARGB(255, 243, 241, 241),
                      highlightColor: Color.fromARGB(255, 161, 161, 159),
                      child: Column(children: [
                        RadioListTile(
                          title: Text(
                            'Standard Delivery'.tr,
                            style: TextStyle(
                              fontFamily: AppTheme.fontPoppinsMedium,
                              color: Theme.of(context).iconTheme.color,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          value: 1,
                          groupValue: controller.deliveryId.value,
                          onChanged: (int? value) {
                            controller.deliveryId.value = value!;
                          },
                        ),
                        kSpaceVert20,
                        RadioListTile(
                          title: Text(
                            'Express delivery'.tr,
                            style: TextStyle(
                              fontFamily: AppTheme.fontPoppinsMedium,
                              color: Theme.of(context).iconTheme.color,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          value: 2,
                          groupValue: controller.deliveryId.value,
                          onChanged: (int? value) {
                            controller.deliveryId.value = value!;
                          },
                        ),
                      ]));
                }
                return StatefulBuilder(builder: (context, setState) {
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: controller.allBuyerDeliveryModeList.length,
                    itemBuilder: (context, index) {
                      Delivery delivery =
                          controller.allBuyerDeliveryModeList[index];
                      return Column(children: [
                        RadioListTile<int?>(
                          title: Text(
                            '${delivery.modeLivFr}'.tr,
                            style: TextStyle(
                              fontFamily: AppTheme.fontPoppinsMedium,
                              color: Theme.of(context).iconTheme.color,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          value: delivery.id,
                          groupValue: controller.deliveryId.value,
                          onChanged: (int? value) {
                            setState(() {
                              controller.deliveryId.value =
                                  delivery.id = value!;
                            });
                          },
                        ),
                        controller.deliveryId.value == delivery.id
                            ? Container(
                                margin: EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  '${delivery.remark}'.replaceAll("|", "\n").tr,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontPoppinsMedium,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            : Container(),
                        kSpaceVert20,
                        // RadioListTile(
                        //   title: Text(
                        //     'Express delivery'.tr,
                        //     style: GoogleFonts.getFont(
                        //       "Poppins",
                        //       color: Theme.of(context).iconTheme.color,
                        //       fontWeight: FontWeight.w500,
                        //       fontSize: 14,
                        //     ),
                        //   ),
                        //   value: 2,
                        //   groupValue: controller.deliveryId.value,
                        //   onChanged: (value) {

                        //       controller.deliveryId.value = value!;

                        //   },
                        // ),
                      ]);
                    },
                  );
                });
              })),
          Container(
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ScreensTitle(
                  title: "Buyer's address".tr,
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                        context,
                        PageTransition(
                            type: PageTransitionType.leftToRight,
                            duration: Duration(milliseconds: 1000),
                            child: EditProfileScreen()));
                    // Get.toNamed(Routes.E_PROFILE);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(left: 20, right: 20),
                    child: Text(
                      "Change".tr,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headline1!.copyWith(
                          color: const Color.fromARGB(255, 237, 81, 7)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(15),
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Color.fromARGB(255, 231, 227, 227),
                    spreadRadius: 4,
                    blurRadius: 7,
                    offset: Offset(1, 1),
                  )
                ],
                color: Color.fromARGB(235, 255, 255, 255),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
              child: UserWidget()),
          kSpaceVert20,
          Container(
              alignment: Alignment.bottomCenter,
              child: ElevatedButton(
                style: ButtonStyle(
                  padding: MaterialStateProperty.all(
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 50)),
                  foregroundColor:
                      MaterialStateProperty.all<Color>(Colors.white),
                  backgroundColor: MaterialStateProperty.all<Color>(
                    const Color.fromARGB(255, 237, 81, 7),
                  ),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(32.0),
                      ),
                    ),
                  ),
                  minimumSize: MaterialStateProperty.all<Size>(
                    const Size(100, 30),
                  ),
                ),
                onPressed: () {
                  if (controller.currentProcessIndex.value < 3) {
                    controller.currentProcessIndex.value++;
                    print(controller.currentProcessIndex.value);
                  }

                  // commandController.getAllSousCategories(selectedLanguage);
                },
                child: Text(
                  "Next".tr,
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              )),
        ],
      )),
    );
  }
}


// class Categorie {
//   const Categorie({this.title, this.icon, this.image});
//   final String? title;
//   final IconData? icon;
//   final String? image;
// }

