import 'package:flutter/material.dart';
import 'package:followup/app/data/models/stockInfo.dart';
import 'package:followup/app/modules/Languages/view/local-widgets/stock-product-tile.dart';
import 'package:followup/app/modules/operation/controllers/operation_controller.dart';
import 'package:followup/app/modules/operation/views/local-widgets/product_tile.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../services/TranslationService.dart';
import '../controller/languages_controller.dart';
import '../../../../utils/assets.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/size.dart';
import '../../../../utils/styles.dart';

class StockTrackingScreen extends GetView<OperationController> {
  const StockTrackingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: Text(
          "Inventory tracking".tr,
          textAlign: TextAlign.left,
          style: const TextStyle(
            color: Colors.black,
            fontFamily: "Poppins",
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: buildTabContent(context),
    );
  }

  Widget buildTabContent(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Colors.white, // Set background color to white
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10), // Add padding
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Obx(() {
                if (controller.isLoading.value) {
                  return Shimmer.fromColors(
                    baseColor: Color.fromARGB(255, 243, 241, 241),
                    highlightColor: Color.fromARGB(255, 161, 161, 159),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            "Orders".tr,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 20.0, // Increase font size
                              color: Theme.of(context).textTheme.headline1!.color,
                            ),
                          ),
                        ),
                        SizedBox(height: 10), // Add spacing
                        for (var i = 0; i < 10; i++)
                          Container(
                            height: 70,
                            width: double.infinity,
                            margin: EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                      ],
                    ),
                  );
                }
                if (controller.stockInfoList.isEmpty) {
                  return Container(
                    alignment: Alignment.center,
                    margin: const EdgeInsets.symmetric(vertical: 200),
                    child: Text(
                      "There are no items in stock".tr, // Adjust text
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        fontSize: 18.0,
                        color: Theme.of(context).iconTheme.color,
                      ),
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ' ${controller.stockInfoList.length}' + " " + 'Products'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w700,
                        color: Color.fromARGB(255, 129, 129, 129),
                        fontSize: 20.0, // Increase font size
                      ),
                    ),
                    const SizedBox(height: 20), // Add spacing
                    ListView.builder(
                      reverse: true,
                      itemCount: controller.stockInfoList.length,
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (ctx, index) {
                        var outputFormat = DateFormat('dd MMMM, yyyy (hh:mm)', Intl.getCurrentLocale());
                        StockInfo stockItem = controller.stockInfoList[index];
                        var outputDate = outputFormat.format(DateTime.parse(stockItem.createdat.toString()));

                        return StockProductTileWidget(
                          fromSource: "suiviv-de-stock",
                          stockItem: stockItem,
                          outputDate: outputDate,
                          givenMarg: const EdgeInsets.symmetric(vertical: 10, horizontal: 5.0),
                        );
                        // return InkWell(
                        //   onTap: () {
                        //     // Handle onTap
                        //   },
                        //   child: Container(
                        //     margin: EdgeInsets.symmetric(vertical: 10),
                        //     padding: EdgeInsets.all(10),
                        //     decoration: BoxDecoration(
                        //       borderRadius: BorderRadius.circular(20),
                        //       boxShadow: [
                        //         BoxShadow(
                        //           color: Color.fromARGB(255, 145, 145, 145),
                        //           offset: Offset(0.0, 6.0),
                        //           blurRadius: 10.0,
                        //           spreadRadius: 0.0,
                        //         ),
                        //       ],
                        //       color: Colors.white,
                        //     ),
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //       children: [
                        //         Image.asset(coliIcon, height: 30),
                        //         const SizedBox(
                        //           width: 15,
                        //         ),
                        //         Expanded(
                        //           child: Column(
                        //             crossAxisAlignment: CrossAxisAlignment.start,
                        //             children: [
                        //               Text(
                        //                 'Colie'.tr + ' ${stockItem.referenceColie}',
                        //                 style: TextStyle(
                        //                   fontFamily: "Poppins",
                        //                   fontWeight: FontWeight.w700,
                        //                   color: Theme.of(context).iconTheme.color,
                        //                   fontSize: 16.0,
                        //                 ),
                        //               ),
                        //               SizedBox(height: 5), // Add spacing
                        //               Text(
                        //                 outputDate,
                        //                 style: TextStyle(
                        //                   fontFamily: "Poppins",
                        //                   fontWeight: FontWeight.w800,
                        //                   color: Colors.grey,
                        //                   fontSize: 12.0,
                        //                 ),
                        //               ),
                        //             ],
                        //           ),
                        //         ),
                        //         Column(
                        //           crossAxisAlignment: CrossAxisAlignment.end,
                        //           children: [
                        //             Text(
                        //               '${stockItem.quantiteDisponible} U',
                        //               style: TextStyle(
                        //                 fontFamily: "Poppins",
                        //                 fontWeight: FontWeight.w800,
                        //                 color: Colors.green,
                        //                 fontSize: 16.0,
                        //               ),
                        //             ),
                        //           ],
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // );
                      },
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget OrderWidget(BuildContext context, String title, {required color}) {
//   return Row(
//     children: [
//       kSpaceHor20,
//       Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Text(
//             "$title",
//             style: TextStyle(
//               fontFamily: "Poppins",
//               fontSize: 20,
//               color: color,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       )
//     ],
//   );
// }

class ChooseLanguage extends StatelessWidget {
  const ChooseLanguage({Key? key}) : super(key: key);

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
              "Choose language".tr,
              textAlign: TextAlign.left,
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w500,
                fontSize: 15.0,
                color: Theme.of(context).textTheme.headline1!.color,
                //  fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LanguageBuilder extends GetView<LanguageController> {
  // Initialize selectedLanguage with the index of the current language
  final int defaultLanguageIndex;

  LanguageBuilder({this.defaultLanguageIndex = 0});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 3,
      crossAxisSpacing: 4.0,
      mainAxisSpacing: 8.0,
      childAspectRatio: 5 / 6,
      physics: const NeverScrollableScrollPhysics(),
      children: List.generate(
        controller.languages.length,
        (index) {
          return StatefulBuilder(
            builder: (context, setState) {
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
                      AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          // height: width * 0.30,
                          // width: width * 0.30,
                          padding: const EdgeInsets.all(10.0),
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(Radius.circular(10)),
                            color: controller.selectedLanguage == index ? MyColors.blue : const Color.fromARGB(255, 234, 235, 238),
                            border: Border.all(color: Colors.transparent, width: 1),
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Image(
                                  width: width * 0.2,
                                  fit: BoxFit.contain,
                                  image: AssetImage(
                                    controller.languages[index]["image"],
                                  ),
                                ),
                              ),
                            ],
                          ),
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
            },
          );
        },
      ),
    );
  }
}
