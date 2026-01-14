import 'package:auto_animated/auto_animated.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Products/view/products_screen.dart';

import '../../../../../../models/Products.dart';
import '../../../../../../routes/app_routes.dart';
import '../../../../Categories/controller/categories_controller.dart';
import '../../../../../../widgets/spaces.dart';
import '../../../../Favorite/Favorite.dart';
import '../../../../Products/controller/Product_controller.dart';

class ProductsLiked extends GetView<ProductsController> {
  @override
  Widget build(BuildContext context) {
    final scrollController = ScrollController();
    const listShowItemDuration = Duration(milliseconds: 250);

    Widget buildAnimatedItem(
      BuildContext context,
      int index,
      Animation<double> animation,
    ) {
      Product product = controller.favoriteProducts[index];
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
              Get.to(() => ProductScreen(
                    product: product,
                  ));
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
    // For example wrap with fade transition

    return Obx(() {
      if (controller.favoriteProducts.isEmpty) {
        return Container();
      }
      return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20.0),
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  child: Container(
                    child: Text("Favorite products".tr,
                        style: Theme.of(context).textTheme.headline2),
                  ),
                ),
                InkWell(
                  onTap: () {
                    controller.page.value = 1;
                    controller.getFavoriteProducts(controller.page.value);
                    Navigator.push(
                        context,
                        PageTransition(
                            type: PageTransitionType.leftToRight,
                            duration: Duration(milliseconds: 1000),
                            child: FavouriteProductsScreen()));
                    // Get.toNamed(Routes.FAVOURITE_PRODUCTS);
                  },
                  child: Container(
                    child: Text(
                      "See all".tr,
                      style: Theme.of(context)
                          .textTheme
                          .headline1!
                          .copyWith(color: Color.fromARGB(255, 247, 121, 18)),
                    ),
                  ),
                ),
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
                    itemCount: controller.favoriteProducts.length,
                    itemBuilder: buildAnimatedItem),
              ],
            ),
          ),
          kSpaceVert10,
        ],
      );
    });
  }
}
