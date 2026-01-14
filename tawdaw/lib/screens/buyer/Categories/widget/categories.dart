import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Categories/controller/categories_controller.dart';
import 'package:tawdaw/models/Categories.dart';
import 'package:tawdaw/screens/buyer/Languages/controller/languages_controller.dart';
import 'package:tawdaw/screens/buyer/Products/view/all_product.dart';
import 'package:tawdaw/utils/assets.dart';
import 'package:tawdaw/utils/size.dart';

import '../../../../routes/app_routes.dart';
import '../../../../widgets/spaces.dart';
import 'dart:math' as math;

import '../../Products/controller/Product_controller.dart';
import '../sous_category/sous_category.dart';

class CategoriesWidget extends GetView<CategoriesController> {
  final ProductsController productsController = Get.find();
  final LanguageController languageController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      child: Obx(() {
        return Column(
          children: [
            ListView.builder(
              itemCount: controller.allCategories.length,
              controller: controller.scrollController,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (ctx, index) {
                Categories category = controller.allCategories[index];

                return InkWell(
                  onTap: () {
                    controller.SelectedCategory.value = index;

                    if (index == 0) {
                      // controller.scrollToIndex(index);
                      productsController.page.value = 1;
                      productsController.getAllConfirmedProducts(
                          productsController.page.value);

                      Navigator.push(
                          context,
                          PageTransition(
                              type: PageTransitionType.leftToRight,
                              duration: Duration(milliseconds: 1000),
                              child: AllProducts()));
                      // Get.toNamed(Routes.ALL_PRODUCTS);
                    } else {
                      controller.SelectedCategory.value = index;
                      controller.getAllSousCategoriesById(category.id);
                      // productsController.categoryId.value = category.id ;
                      productsController.getAllCategoryProducts(
                          category.id, productsController.page.value);

                      Navigator.push(
                          context,
                          PageTransition(
                              type: PageTransitionType.leftToRight,
                              duration: Duration(milliseconds: 1000),
                              child: SousCategoriesScreen()));
                      // Get.toNamed(Routes.SOUS_CATEGORY);

                      // Navigator.push(
                      //     context,
                      //     PageTransition(
                      //       type: PageTransitionType.leftToRight,
                      //       duration: Duration(milliseconds: 600),
                      //       child: SousCategoriesScreen(),
                      //     ));
                    }
                  },
                  child: Container(
                      height: 150,
                      width: width,
                      alignment: Alignment.bottomLeft,
                      margin: const EdgeInsets.symmetric(
                          vertical: 15.0, horizontal: 5),
                      decoration: BoxDecoration(
                        color: Colors.primaries[
                                math.Random().nextInt(Colors.primaries.length)]
                            .withOpacity(0.5),
                        image: DecorationImage(
                            fit: BoxFit.cover,
                            colorFilter: ColorFilter.srgbToLinearGamma(),
                            image: NetworkImage("${category.imageUrl}")),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).shadowColor,
                            offset: const Offset(
                              0.0,
                              6.0,
                            ),
                            blurRadius: 10.0,
                            spreadRadius: 0.0,
                          ), //BoxShadow
                        ],
                        borderRadius:
                            const BorderRadius.all(Radius.circular(20)),
                      ),
                      child: Stack(
                        alignment: Alignment.bottomLeft,
                        children: [
                          Container(
                            height: 150,
                            decoration: BoxDecoration(
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(20)),
                                gradient: LinearGradient(
                                    begin: FractionalOffset.topCenter,
                                    end: FractionalOffset.bottomCenter,
                                    colors: [
                                      Colors.grey.withOpacity(0.0),
                                      Colors.black,
                                    ],
                                    stops: [
                                      0.0,
                                      1.5
                                    ])),
                          ),
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              child: Text(
                                '${languageController.translationService.toString() == "fr" ? category.nameCatFr : category.nameCatAr}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    fontSize: 15.0),
                              )),
                        ],
                      )),
                );
              },
            ),
          ],
        );
      }),
    );
  }
}
