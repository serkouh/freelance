import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shimmer/shimmer.dart';
import 'package:tawdaw/screens/buyer/Compte/view/profile/EditProfileScreen.dart';

import '../../../../../../Routes/app_routes.dart';
import '../../../../../../Values/AppTheme.dart';
import '../../../../../../models/Products.dart';
import '../../../../../../services/auth_service.dart';
import '../../../../../../utils/colors.dart';
import '../../../../../../utils/size.dart';
import '../../../../cart/controller/cart_controller.dart';
import '../../../controller/command_controller.dart';
import '../../../../../../widgets/spaces.dart';
import '../Payement/paymentWidget.dart';
import '../widget/Title.dart';
import '../widget/devisWidget.dart';
import '../widget/orderTitle.dart';
import '../widget/userInfo.dart';

class ConfirmationWidget extends GetView<CommandController> {
  CartController cartController = Get.put(CartController());

  ConfirmationWidget({key, this.product, this.qte, required cartList});
  Product? product;
  int? qte;
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.allBuyerDeliveryModeList.isEmpty ||
          controller.isLoading.value) {
        return Shimmer.fromColors(
            baseColor: Color.fromARGB(255, 243, 241, 241),
            highlightColor: Color.fromARGB(255, 161, 161, 159),
            child: Column(children: [
              RadioListTile(
                title: Text(
                  'Standard Payement'.tr,
                  style: TextStyle(
                    fontFamily: AppTheme.fontPoppinsMedium,
                    color: Theme.of(context).iconTheme.color,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                value: 1,
                groupValue: controller.payementId.value,
                onChanged: (int? value) {
                  controller.payementId.value = value!;
                },
              ),
              kSpaceVert20,
              RadioListTile(
                title: Text(
                  'Payement'.tr,
                  style: TextStyle(
                    fontFamily: AppTheme.fontPoppinsMedium,
                    color: Theme.of(context).iconTheme.color,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                value: 2,
                groupValue: controller.payementId.value,
                onChanged: (int? value) {
                  controller.payementId.value = value!;
                },
              ),
            ]));
      }
      return Container(
        width: MediaQuery.of(context).size.width,
        child: SingleChildScrollView(
            child: Column(
          children: [
            ScreensTitle(
              title: "Your order",
            ),
            DevisWidget(
              product: product,
              qte: qte,
              listProduct: cartController.cartProducts,
              paymenyId: controller.payementId.value - 1,
              deliveryId: controller.deliveryId.value - 1,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ScreensTitle(
                  title: "Delivery method",
                ),
                ChangeButton(onPressed: () {
                  controller.currentProcessIndex.value = 0;
                })
              ],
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
                child: Text(
                  '${controller.allBuyerDeliveryModeList[controller.deliveryId.value - 1].modeLivFr}'
                      .tr,
                  style: TextStyle(
                    fontFamily: AppTheme.fontPoppinsMedium,
                    color: Theme.of(context).iconTheme.color,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                )),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ScreensTitle(
                  title: "Method of payment",
                ),
                ChangeButton(onPressed: () {
                  controller.currentProcessIndex.value = 1;
                })
              ],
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
                child: Text(
                  '${controller.allBuyerPaymentModeList[controller.payementId.value - 1].modePayFr} | ${controller.allBuyerPaymentModeList[controller.payementId.value - 1].modePayAr}'
                      .tr,
                  style: TextStyle(
                    fontFamily: AppTheme.fontPoppinsMedium,
                    color: Theme.of(context).iconTheme.color,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                )),
            Container(
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ScreensTitle(
                    title: "buyer's address".tr,
                  ),
                  ChangeButton(onPressed: () {
                    Navigator.push(
                        context,
                        PageTransition(
                            type: PageTransitionType.leftToRight,
                            duration: Duration(milliseconds: 1000),
                            child: EditProfileScreen()));
                    // Get.toNamed(Routes.E_PROFILE);
                  })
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
            Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: LoadingAnimationWidget.flickr(
                    leftDotColor: const Color.fromARGB(255, 20, 168, 194),
                    rightDotColor: MyColors.whitePink,
                    size: height * 0.05,
                  ),
                );
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                      alignment: Alignment.bottomCenter,
                      child: ElevatedButton(
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 50)),
                          foregroundColor:
                              MaterialStateProperty.all<Color>(Colors.white),
                          backgroundColor: MaterialStateProperty.all<Color>(
                            const Color.fromARGB(255, 237, 81, 7),
                          ),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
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
                          if (controller.currentProcessIndex.value > 0) {
                            controller.currentProcessIndex.value--;
                          }
                        },
                        child: Text(
                          "Back".tr,
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      )),
                  Container(
                      alignment: Alignment.bottomCenter,
                      child: ElevatedButton(
                        style: ButtonStyle(
                          padding: MaterialStateProperty.all(
                              const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 50)),
                          foregroundColor:
                              MaterialStateProperty.all<Color>(Colors.white),
                          backgroundColor: MaterialStateProperty.all<Color>(
                            const Color.fromARGB(255, 237, 81, 7),
                          ),
                          shape:
                              MaterialStateProperty.all<RoundedRectangleBorder>(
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
                          if (controller.currentProcessIndex.value == 2) {
                            if (product != null) {
                              controller.passDirectCommand(product, qte);
                            } else {
                              controller.passCommand();
                            }
                            // Get.back();
                          }

                          // commandController.getAllSousCategories(selectedLanguage);
                        },
                        child: Text(
                          "Validate".tr,
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      )),
                ],
              );
            })
          ],
        )),
      );
    });
  }
}

class ChangeButton extends StatelessWidget {
  ChangeButton({
    key,
    required this.onPressed,
  });
  Null Function() onPressed;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.only(left: 20, right: 20),
        child: Text(
          "Change".tr,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headline1!
              .copyWith(color: const Color.fromARGB(255, 237, 81, 7)),
        ),
      ),
    );
  }
}
// class Categorie {
//   const Categorie({this.title, this.icon, this.image});
//   final String? title;
//   final IconData? icon;
//   final String? image;
// }

