import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shimmer/shimmer.dart';
import 'package:tawdaw/models/SubCategories.dart';
import 'package:tawdaw/models/souCategories.dart';
import 'package:tawdaw/screens/buyer/Categories/controller/categories_controller.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/all_categoryProducts.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/choose_category.dart';
import 'package:tawdaw/screens/buyer/Languages/controller/languages_controller.dart';

import '../../../../routes/app_routes.dart';
import '../../../../utils/size.dart';
import '../../../../widgets/spaces.dart';
import '../../Products/controller/Product_controller.dart';
import '../../Products/view/ProductsListScreen.dart';

class SousCategoriesWidget extends GetView<CategoriesController> {
  final ProductsController productsController = Get.find();
  final LanguageController languageController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.allSousCategories.isEmpty && controller.isLoading.value) {
        return Shimmer.fromColors(
          baseColor: Color.fromARGB(255, 243, 241, 241),
          highlightColor: Color.fromARGB(255, 161, 161, 159),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  "Choose the Sub categories".tr,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 15.0,
                      color: Theme.of(context).textTheme.headline1!.color),
                ),
              ),
              for (var i = 0; i < 10; i++)
                Container(
                    height: 70,
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(20)))
            ],
          ),
        );
      }
      if (controller.allSousCategories.isNotEmpty) {
        return Column(
          children: [
            Container(
                margin: const EdgeInsets.only(top: 20, left: 20),
                child: ChooseCategory(title: "Choose the Sub categories")),
            kSpaceVert20,
            ListView.builder(
              itemCount: controller.allSousCategories.length,
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (ctx, index) {
                Subcategories sousCategories =
                    controller.allSousCategories[index];
                return InkWell(
                  onTap: () {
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
                      // controller.getAllProducts(
                      //     controller.SelectedSousCategory.value);
                      productsController.allConfirmedProductsBySubCategory
                          .clear();
                      productsController.page.value = 1;
                      productsController.getAllConfirmedProductsBySubCategory(
                          sousCategories.id, productsController.page.value);
                      Navigator.push(
                          context,
                          PageTransition(
                              type: PageTransitionType.leftToRight,
                              duration: const Duration(milliseconds: 1000),
                              child: ProductsScreenList(
                                  sousCategoryId: sousCategories.id)));
                    }
                  },
                  child: Container(
                    height: 80,
                    width: width,
                    alignment: Alignment.center,
                    margin: const EdgeInsets.symmetric(
                        vertical: 10.0, horizontal: 5),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      color: Theme.of(context).cardColor,
                      image: DecorationImage(
                          image: NetworkImage(
                            '${sousCategories.imageUrl}',
                          ),
                          fit: BoxFit.contain),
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
                          padding: const EdgeInsets.only(bottom: 10, left: 10),
                          child: Row(
                            children: [
                              Expanded(
                                  flex: 6,
                                  child: Text(
                                    '${languageController.translationService.toString() == "fr" ? sousCategories.nameScatFr : sousCategories.nameScatAr}',
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        fontSize: 15.0),
                                  )),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      }

      return Container();
    });
  }
}
