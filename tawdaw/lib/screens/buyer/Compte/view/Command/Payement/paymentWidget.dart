import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:shimmer/shimmer.dart';
import 'package:tawdaw/models/cartProduct.dart';
import 'package:tawdaw/screens/buyer/Compte/view/profile/EditProfileScreen.dart';
import 'package:tawdaw/utils/assets.dart';
import 'package:tawdaw/utils/size.dart';

import 'dart:math' as math;

import '../../../../../../Values/AppTheme.dart';
import '../../../../../../models/Products.dart';
import '../../../../../../models/payment.dart';
import '../../../../Languages/controller/languages_controller.dart';
import '../../../../cart/controller/cart_controller.dart';
import '../../../controller/command_controller.dart';
import '../../../../../../widgets/reusableButton.dart';
import '../../../../../../widgets/spaces.dart';
import '../../../../Products/widgets/addtocartButton.dart';
import '../widget/Title.dart';
import '../widget/devisWidget.dart';
import '../widget/orderTitle.dart';

class PaymentsPart extends GetView<CommandController> {
  CartController cartController = Get.put(CartController());
  final LanguageController languageController = Get.find();

  PaymentsPart({key, this.product, this.qte, this.cartProduct});

  Product? product;
  int? qte;
  List<CartProduct>? cartProduct;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      child: SingleChildScrollView(
          child: Column(
        children: [
          ScreensTitle(
            title: "Choose a payment method",
          ),
          Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.symmetric(vertical: 15),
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
                return StatefulBuilder(builder: (context, setState) {
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: controller.allBuyerPaymentModeList.length,
                    itemBuilder: (context, index) {
                      Payement payement =
                          controller.allBuyerPaymentModeList[index];
                      return Column(children: [
                        RadioListTile<int?>(
                          title: Text(
                            // " ${receivedData} " ,
                            '${payement.modePayFr} | ${payement.modePayAr}'.tr,
                            style: TextStyle(
                              fontFamily: AppTheme.fontPoppinsMedium,
                              color: Theme.of(context).iconTheme.color,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          value: payement.id,
                          groupValue: controller.payementId.value,
                          onChanged: (value) {
                            setState(() {
                              controller.payementId.value =
                                  payement.id = value!;
                            });
                          },
                        ),

                        index == 1
                            ? Container(
                                margin: EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  '${languageController.translationService.toString() == "fr" ? "(20 Dh) de réduction sur la facture totale" : "خصم 20 درهم من اجمالي الفاتورة"}'
                                      .tr,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontPoppinsMedium,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            : Container(),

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
                        //   groupValue: controller.payementId.value,
                        //   onChanged: (value) {

                        //       controller.payementId.value = value!;

                        //   },
                        // ),
                      ]);
                    },
                  );
                });
              })),
          Obx(() {
            return DevisWidget(
              product: product,
              qte: qte,
              listProduct: cartController.cartProducts,
              paymenyId: controller.payementId.value - 1,
              deliveryId: controller.deliveryId.value - 1,
            );
          }),
          kSpaceVert20,
          Row(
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
                      }
                    },
                    child: Text(
                      "Confirm".tr,
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  )),
            ],
          ),
        ],
      )),
    );
  }
}



// class TotalPriceWidget extends StatelessWidget {

//   const TotalPriceWidget({key});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           flex: 4,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.start,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Container(
//                     alignment: Alignment.bottomLeft,
//                     child: Text(
//                       "Products".tr,
//                       textAlign: TextAlign.start,
//                       style: TextStyle(
//                           fontFamily: "Poppins",
//                           fontWeight: FontWeight.w500,
//                           fontSize: 12.0,
//                           color: Theme.of(context).iconTheme.color
//                           //  fontSize: 15,
//                           ),
//                     ),
//                   ),
//                   Container(
//                     alignment: Alignment.topLeft,
//                     child: Text(
//                       "18.00 Dh",
//                       textAlign: TextAlign.left,
//                       style: TextStyle(
//                           fontFamily: "Poppins",
//                           fontWeight: FontWeight.w600,
//                           fontSize: 13.0,
//                           color: Theme.of(context).iconTheme.color
//                           //  fontSize: 15,
//                           ),
//                     ),
//                   ),
//                 ],
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Container(
//                     alignment: Alignment.bottomLeft,
//                     child: Text(
//                       "Delivery".tr,
//                       textAlign: TextAlign.start,
//                       style: TextStyle(
//                           fontFamily: "Poppins",
//                           fontWeight: FontWeight.w500,
//                           fontSize: 12.0,
//                           color: Theme.of(context).iconTheme.color
//                           //  fontSize: 15,
//                           ),
//                     ),
//                   ),
//                   Container(
//                     alignment: Alignment.topLeft,
//                     child: Text(
//                       "18.00 Dh",
//                       textAlign: TextAlign.left,
//                       style: TextStyle(
//                           fontFamily: "Poppins",
//                           fontWeight: FontWeight.w600,
//                           fontSize: 14.0,
//                           color: Theme.of(context).iconTheme.color
//                           //  fontSize: 15,
//                           ),
//                     ),
//                   ),
//                 ],
//               ),
//               Divider(
//                 color: Colors.grey,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Container(
//                     alignment: Alignment.bottomLeft,
//                     child: Text(
//                       "Total".tr,
//                       textAlign: TextAlign.start,
//                       style: TextStyle(
//                           fontFamily: "Poppins",
//                           fontWeight: FontWeight.w500,
//                           fontSize: 12.0,
//                           color: Theme.of(context).iconTheme.color
//                           //  fontSize: 15,
//                           ),
//                     ),
//                   ),
//                   Container(
//                     alignment: Alignment.topLeft,
//                     child: Text(
//                       "18.00 Dh",
//                       textAlign: TextAlign.left,
//                       style: TextStyle(
//                           fontFamily: "Poppins",
//                           fontWeight: FontWeight.w700,
//                           fontSize: 15.0,
//                           color: Theme.of(context).iconTheme.color
//                           //  fontSize: 15,
//                           ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         )
//       ],
//     );
//   }
// }

// class Categorie {
//   const Categorie({this.title, this.icon, this.image});
//   final String? title;
//   final IconData? icon;
//   final String? image;
// }

