import 'package:auto_animated/auto_animated.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Categories/controller/categories_controller.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/all_categoryProducts.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/choose_category.dart';
import 'package:tawdaw/screens/buyer/Products/view/all_product.dart';
import 'package:tawdaw/widgets/CachedNetworkImage.dart';

import '../../../../models/Products.dart';
import '../../../../models/cart.dart';
import '../../../../routes/app_routes.dart';
import '../../../../services/auth_service.dart';
import '../../../../utils/size.dart';
import '../../../../widgets/product_image.dart';
import '../../../../widgets/ratingBar.dart';
import '../../../../widgets/spaces.dart';
import '../../Products/controller/Product_controller.dart';
import '../../Products/view/products_screen.dart';
import '../../cart/controller/cart_controller.dart';

class CategoryProducts extends GetView<ProductsController> {
  final CartController cartController = Get.put(CartController());
  final scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final scrollController = ScrollController();
    const listShowItemDuration = Duration(milliseconds: 250);
    Widget buildAnimatedItem(
      BuildContext context,
      int index,
      Animation<double> animation,
    ) {
      Product product = controller.allConfirmedProductsByCategory[index];

      return FadeTransition(
        opacity: Tween<double>(
          begin: 0,
          end: 1,
        ).animate(animation),
        // And slide transition
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.1),
            end: Offset.zero,
          ).animate(animation),
          // Paste you Widget
          child: InkWell(
            onTap: () {
              // Navigator.push(
              //     context,
              //     PageTransition(
              //         type: PageTransitionType.leftToRight,
              //         duration: Duration(milliseconds: 1000),
              //         child: ProductScreen(
              //           product: product,
              //         )));
              // Get.to(() => ProductScreen(
              //       product: product,
              //     ));

              controller.saveRecentProducts(product);
              controller.productsImages.clear();
              if (product.media!.isEmpty) {
                controller.productsImages.add(CachedNetImage(
                  url:
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTVe1vIqxeOWyIxvMZ9Ndcj2-wstLthoqtQCw&usqp=CAU",
                  height: 250,
                  width: 150,
                  borderRadius: BorderRadius.circular(50),
                ));
                Get.to(() => ProductScreen(
                      product: product,
                    ));
              } else {
                product.media!.forEach((image) {
                  controller.productsImages.add(
                    CachedNetImage(
                        url: image.originalUrl,
                        fit: BoxFit.cover,
                        borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(40),
                            bottomRight: Radius.circular(40))),
                  );
                });
                Navigator.push(
                    context,
                    PageTransition(
                      type: PageTransitionType.bottomToTop,
                      duration: const Duration(milliseconds: 600),
                      child: ProductScreen(
                        product: product,
                      ),
                    ));
              }
            },
            child: Container(
              height: 200,
              child: Column(
                children: [
                  kSpaceVert10,
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 150,
                        height: 130,
                        margin:
                            const EdgeInsets.only(top: 40.0, left: 6, right: 6),
                        decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).shadowColor,
                                offset: const Offset(
                                  0.0,
                                  3.0,
                                ),
                                blurRadius: 2.0,
                                spreadRadius: 0.0,
                              ), //BoxShadow
                            ],
                            borderRadius:
                                const BorderRadius.all(Radius.circular(90))),
                        alignment: Alignment.center,
                      ),
                      Container(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              child: product.media!.isEmpty
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8.0),
                                      child: Image.network(
                                        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSNWWw7YGFwtRifylKXzcSmjxVge-1NbfCaCw&usqp=CAU',
                                        width: 100,
                                        height: 100,
                                      ),
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(80.0),
                                      child: Image.network(
                                        '${product.media![0].originalUrl}',
                                        width: 100,
                                        height: 100,
                                      ),
                                    ),
                            ),
                            kSpaceHor10,
                            Container(
                              width: 100,
                              child: Text(
                                '${product.nameProduct}',
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).iconTheme.color,
                                    fontSize: 15.0),
                              ),
                            ),
                            if (Get.find<AuthService>()
                                    .user
                                    .value
                                    .token
                                    .toString() !=
                                "null")
                              Text(
                                product.productsWithPrice != null &&
                                        product.productsWithPrice!.reelPrice !=
                                            "0.00"
                                    ? '${product.productsWithPrice!.reelPrice} Dh'
                                    : "",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w700,
                                    color: Colors.green,
                                    fontSize: 12.0),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Obx(() {
      var isLoading = controller.isLoading.value;
      // if (isLoading) {
      //   return CircularProgressIndicator();
      // }
      if (controller.allConfirmedProductsByCategory.isEmpty) {
        return Container();
      }
      return Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20.0),
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ChooseCategory(title: "Products in this category"),
                InkWell(
                    child: Text(
                      "See all".tr,
                      style: Theme.of(context)
                          .textTheme
                          .headline1!
                          .copyWith(color: Color.fromARGB(255, 247, 121, 18)),
                    ),
                    onTap: () {
                      Navigator.push(
                          context,
                          PageTransition(
                              type: PageTransitionType.leftToRight,
                              duration: Duration(milliseconds: 1000),
                              child: AllCategoryProducts()));

                      // Get.toNamed(Routes.ALL_CATEGORYPRODUCTS);
                    }),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: CustomScrollView(
              // Must add scrollController to sliver root
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              slivers: <Widget>[
                LiveSliverList(
                    // And attach root sliver scrollController to widgets
                    controller: scrollController,
                    showItemDuration: listShowItemDuration,
                    itemCount: controller.allConfirmedProductsByCategory.length,
                    itemBuilder: buildAnimatedItem),
              ],
            ),
          ),
          kSpaceVert10,
          // SizedBox(
          //   height: 70,
          //   child: ListView.builder(
          //     padding: EdgeInsets.zero,
          //     itemCount: controller.allConfirmedProductsByCategory.length,
          //     itemBuilder: buildAnimatedItem,
          //   ),
          // ),
        ],
      );
    });
  }
}
