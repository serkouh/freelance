import 'package:auto_animated/auto_animated.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';

import '../../../../../models/Products.dart';
import '../../../../../services/auth_service.dart';
import '../../../../../widgets/CachedNetworkImage.dart';
import '../../../../../widgets/spaces.dart';
import '../../../Products/controller/Product_controller.dart';
import '../../../Products/view/products_screen.dart';
import 'ListBestPromotionProduct.dart';

class BestPromotedProductsList extends GetView<ProductsController> {
  @override
  Widget build(BuildContext context) {
    final scrollController = ScrollController();

    Widget buildAnimatedItem(
      BuildContext context,
      int index,
      Animation<double> animation,
    ) {
      Product product = controller.bestPromotedProducts[index].product;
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
            child: Container(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 10,
                    ),
                    InkWell(
                      onTap: () {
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
                        margin: const EdgeInsets.symmetric(horizontal: 10.0),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 243, 238, 238),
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
                        child: CachedNetImage(
                          url: (product.media!.isNotEmpty)
                              ? '${product.media![0].originalUrl}'
                              : "",
                          height: 90,
                          width: 90,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    if (Get.find<AuthService>().user.value.token.toString() !=
                        "null")
                      Container(
                        height: 20,
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              product.productsWithPrice != null &&
                                      product.productsWithPrice!.reelPrice !=
                                          "0.00"
                                  ? '${product.productsWithPrice!.reelPrice} ' +
                                      'Dh'.tr
                                  : "",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontFamily: "Poppins",
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).iconTheme.color,
                                  fontSize: 12.0),
                            ),
                            // Text(
                            //   product.productsWithPrice != null
                            //       ? product.productsWithPrice!.virtualPrice !=
                            //               null
                            //           ? '${product.productsWithPrice!.virtualPrice} ' +
                            //               'Dh'.tr
                            //           : ""
                            //       : "",
                            //   textAlign: TextAlign.center,
                            //   style: TextStyle(
                            //       fontFamily: "Poppins",
                            //       decoration: TextDecoration.lineThrough,
                            //       fontWeight: FontWeight.w600,
                            //       color: Theme.of(context)
                            //           .textTheme
                            //           .headline3!
                            //           .color,
                            //       fontSize: 10.0),
                            // ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            )),
      );
    }

    // For example wrap with fade transition

    return Obx(() {
      if (controller.bestPromotedProducts.isEmpty) {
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
                Container(
                  child: Container(
                    child: Text("Promotions".tr,
                        style: Theme.of(context).textTheme.headline2),
                  ),
                ),
                InkWell(
                    child: Container(
                      child: Text(
                        "See all".tr,
                        style: Theme.of(context)
                            .textTheme
                            .headline1!
                            .copyWith(color: Color.fromARGB(255, 247, 121, 18)),
                      ),
                    ),
                    onTap: () {
                      controller.page.value = 1;

                      Navigator.push(
                          context,
                          PageTransition(
                            type: PageTransitionType.leftToRight,
                            duration: Duration(milliseconds: 600),
                            child: ListBestPromotionProduct(),
                          ));
                    }),
              ],
            ),
          ),

          Container(
            child: CustomScrollView(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              slivers: <Widget>[
                LiveSliverGrid(
                  // And attach root sliver scrollController to widgets
                  visibleFraction: 0.2, controller: scrollController,
                  itemCount: controller.bestPromotedProducts.length < 16
                      ? controller.bestPromotedProducts.length
                      : 16,
                  itemBuilder: buildAnimatedItem,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4, mainAxisExtent: 150.0),
                ),
              ],
            ),
          )
          // Container(
          //   height: 150,
          //   child: ListView.builder(
          //     scrollDirection: Axis.horizontal,
          //     padding: EdgeInsets.zero,
          //     shrinkWrap: true,
          //     itemCount: controller.bestPromotedProducts.length,
          //     itemBuilder: buildProducts,
          //   ),
          // ),
        ],
      );
    });
  }
}
