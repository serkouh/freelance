import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/routes/app_routes.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/all_categoryProducts.dart';
import 'package:tawdaw/screens/buyer/Languages/controller/languages_controller.dart';

import '../../../../models/SubCategories.dart';
import '../../Products/controller/Product_controller.dart';
import '../controller/categories_controller.dart';
import '../../../../utils/utils.dart';

class SousCategoriesTabsView extends GetView<CategoriesController> {
  SousCategoriesTabsView({
    key,
    required this.index,
  });
  int? index;

  final ProductsController productsController = Get.find();
  final LanguageController languageController = Get.find();

  @override
  Widget build(BuildContext context) {
    Widget buildProducts(
      BuildContext context,
      int index,
    ) {
      Subcategories sousCategories = controller.allSousCategories[index];

      return Obx(() {
        return InkWell(
          onTap: () {
            productsController.page.value = 1;

            controller.SelectedSousCategory.value = index;

            if (index == 0) {
              // controller.scrollToIndex(index);

              Navigator.push(
                  context,
                  PageTransition(
                      type: PageTransitionType.leftToRight,
                      duration: Duration(milliseconds: 1000),
                      child: AllCategoryProducts()));
              // Get.toNamed(Routes.ALL_CATEGORYPRODUCTS);
            } else {
              productsController.allConfirmedProductsBySubCategory.clear();
              productsController.getAllConfirmedProductsBySubCategory(
                  sousCategories.id, productsController.page.value);
            }
          },
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                margin:
                    const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10),
                decoration: BoxDecoration(
                  image: DecorationImage(
                      image: NetworkImage(
                        '${sousCategories.imageUrl}',
                      ),
                      fit: BoxFit.cover),
                  shape: BoxShape.circle,
                  color: Theme.of(context).cardColor,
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
                  // borderRadius: const BorderRadius.all(Radius.circular(20)),
                ),
                child: Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              begin: FractionalOffset.topCenter,
                              end: FractionalOffset.bottomCenter,
                              colors: [
                                Colors.grey.withOpacity(0.0),
                                Color.fromARGB(255, 0, 0, 0),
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
                          '${languageController.translationService.toString() == "fr" ? sousCategories.nameScatFr : sousCategories.nameScatAr}',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontSize: 12.0),
                      ),
                    ),
                  ],
                ),
              ),
              controller.SelectedSousCategory.value == index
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
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemCount: controller.allSousCategories.length,
        itemBuilder: buildProducts,
      ),
    );
  }
}
