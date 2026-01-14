import 'package:auto_animated/auto_animated.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:page_transition/page_transition.dart';

import '../../../../../models/Products.dart';
import '../../../../../widgets/CachedNetworkImage.dart';
import '../../../../../widgets/product_image.dart';
import '../../../Categories/controller/categories_controller.dart';
import '../../../../../widgets/spaces.dart';
import '../../../Products/controller/Product_controller.dart';
import '../../../Products/view/products_screen.dart';

class RecentViewedProductsList extends GetView<ProductsController> {
  @override
  Widget build(BuildContext context) {
    Widget buildProducts(
      BuildContext context,
      int index,
    ) {
      Product product = controller.recentViewedProducts[index];
      return InkWell(
        onTap: () {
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
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10),
          child: Container(
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle),
                    child: SaledProductImage(
                      productImage: product.media!.isNotEmpty
                          ? '${product.media![0].originalUrl}'
                          : "",
                    ),
                  ),
                ),
                kSpaceVert20,
                Expanded(
                  flex: 6,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${product.nameProduct}',
                          maxLines: 1,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w800,
                              color: Theme.of(context).iconTheme.color,
                              fontSize: 15.0),
                        ),
                        Text(
                          product.productsWithPrice != null &&
                                  product.productsWithPrice!.reelPrice != "0.00"
                              ? '${product.productsWithPrice!.reelPrice} ' +
                                  'Dh'.tr
                              : "",
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w600,
                              color:
                                  Theme.of(context).textTheme.headline3!.color,
                              fontSize: 15.0),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      );
    }
    // For example wrap with fade transition

    return Obx(() {
      if (controller.recentViewedProducts.isEmpty) {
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
                    child: Text("Recently Viewed Products".tr,
                        style: Theme.of(context).textTheme.headline2),
                  ),
                ),
              ],
            ),
          ),
          kSpaceVert20,
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            ),
            child: ListView.builder(
              scrollDirection: Axis.vertical,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: controller.recentViewedProducts.length > 4
                  ? 4
                  : controller.recentViewedProducts.length,
              itemBuilder: buildProducts,
            ),
          ),
        ],
      );
    });
  }
}
