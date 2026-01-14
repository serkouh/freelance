import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/models/Categories.dart';
import 'package:tawdaw/screens/buyer/Products/view/all_product.dart';

import 'dart:math' as math;

import '../../../../routes/app_routes.dart';
import '../../../auth/controller/auth_controller.dart';
import '../../Categories/controller/categories_controller.dart';
import '../../../../utils/size.dart';
import '../../Categories/sous_category/sous_category.dart';
import '../../Languages/controller/languages_controller.dart';
import '../../Products/controller/Product_controller.dart';

class HomeCategories extends GetView<CategoriesController> {
  final ProductsController productsController = Get.find();
  final LanguageController languageController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.allCategories.isEmpty) {
        return Container();
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 4.0,
                mainAxisSpacing: 0,
                childAspectRatio: 1.5,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 0),
                shrinkWrap: true,
                children:
                    List.generate(controller.allCategories.length, (index) {
                  Categories category = controller.allCategories[index];

                  return InkWell(
                    onTap: () {
                      controller.SelectedCategory.value = index;

                      if (index == 0) {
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
                        productsController.page.value = 1;

                        controller.getAllSousCategoriesById(category.id);
                        productsController.getAllCategoryProducts(
                            category.id, productsController.page.value);
                        controller.SelectedCategory.value = index;
                        Navigator.push(
                            context,
                            PageTransition(
                                type: PageTransitionType.leftToRight,
                                duration: Duration(milliseconds: 1000),
                                child: SousCategoriesScreen()));

                        // Get.toNamed(Routes.SOUS_CATEGORY);
                      }
                    },
                    child: Container(
                      width: 150,
                      alignment: Alignment.bottomCenter,
                      margin: const EdgeInsets.symmetric(
                          vertical: 5.0, horizontal: 5),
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
                            height: 170,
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
                              margin: const EdgeInsets.symmetric(
                                  vertical: 20.0, horizontal: 5),
                              child: Text(
                                '${languageController.translationService.toString() == "fr" ? category.nameCatFr : category.nameCatAr}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    fontSize: 12.0),
                              ))
                        ],
                      ),
                    ),
                  );
                })),
          ],
        ),
      );
    });
  }
}
