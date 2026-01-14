import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/routes/app_routes.dart';
import 'package:tawdaw/screens/buyer/Languages/controller/languages_controller.dart';
import 'package:tawdaw/screens/buyer/Products/view/all_product.dart';

import '../../../../models/Categories.dart';
import '../../../../services/auth_service.dart';
import '../../Products/controller/Product_controller.dart';
import '../controller/categories_controller.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/utils.dart';

class CategoriesTabsView extends GetView<CategoriesController> {
  final ProductsController productsController = Get.find();
  final LanguageController languageController = Get.find();

  @override
  Widget build(BuildContext context) {
    Widget buildProducts(
      BuildContext context,
      int index,
    ) {
      Categories category = controller.allCategories[index];

      return Obx(() {
        return InkWell(
          onTap: () {
            controller.SelectedCategory.value = index;
            // controller.scrollToIndex(index);
            productsController.page.value = 1;
            if (controller.SelectedCategory.value == 0) {
              productsController.allConfirmedProducts.clear();
              productsController
                  .getAllConfirmedProducts(productsController.page.value);

              // controller.scrollToIndex(index);
              Navigator.push(
                  context,
                  PageTransition(
                      type: PageTransitionType.leftToRight,
                      duration: Duration(milliseconds: 1000),
                      child: AllProducts()));
              // Get.toNamed(Routes.ALL_PRODUCTS);
            }
            if (controller.SelectedCategory.value != 0) {
              productsController.allConfirmedProductsByCategory.clear();

              controller.allSousCategories.value = [];
              controller.getAllSousCategoriesById(category.id);
              productsController.getAllCategoryProducts(
                  category.id, productsController.page.value);
            }
          },
          child: Column(
            children: [
              Container(
                width: 150,
                height: 40,
                margin:
                    const EdgeInsets.symmetric(vertical: 10.0, horizontal: 5),
                decoration: BoxDecoration(
                  image: DecorationImage(
                      image: NetworkImage(
                        '${category.imageUrl}',
                      ),
                      fit: BoxFit.cover),
                  color: controller.SelectedCategory.value == index
                      ? MyColors.blue
                      : Theme.of(context).cardColor,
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
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                ),
                child: Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    Container(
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
                      alignment: Alignment.center,
                      child: Text(
                        Utils.addTreePoints(
                          '${languageController.translationService.toString() == "fr" ? category.nameCatFr : category.nameCatAr}',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontSize: 12.0),
                      ),
                    )
                  ],
                ),
              ),
              controller.SelectedCategory.value == index
                  ? Container(
                      alignment: Alignment.bottomCenter,
                      height: 8,
                      width: 8,
                      decoration: BoxDecoration(
                          color: Color.fromARGB(255, 247, 121, 18),
                          shape: BoxShape.circle),
                    )
                  : Container()
            ],
          ),
        );
      });
    }
    // For example wrap with fade transition

    return Container(
      height: 70,
      child: ListView.builder(
        controller: controller.scrollController,
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: controller.allCategories.length,
        itemBuilder: buildProducts,
      ),
    );
  }
}
