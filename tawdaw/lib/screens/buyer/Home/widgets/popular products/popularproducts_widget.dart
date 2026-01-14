import 'package:auto_animated/auto_animated.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';

import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Home/widgets/popular%20products/ListPopularProducts.dart';

import '../../../../../models/Products.dart';
import '../../../../../services/auth_service.dart';
import '../../../../../widgets/CachedNetworkImage.dart';
import '../../../../../widgets/product_image.dart';
import '../../../Categories/controller/categories_controller.dart';
import '../../../../../widgets/spaces.dart';
import '../../../Products/controller/Product_controller.dart';
import '../../../Products/view/products_screen.dart';

class ProductsList extends GetView<ProductsController> {
  @override
  Widget build(BuildContext context) {
    Widget buildProducts(
      BuildContext context,
      int index,
    ) {
      Product product = controller.popularProducts[index];
      return InkWell(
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
          width: 200,
          margin: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
          ),
          child: Container(
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Container(
                    alignment: Alignment.center,
                    child: SaledProductImage(
                      productImage: product.media!.isNotEmpty
                          ? '${product.media![0].originalUrl}'
                          : "",
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Container(
                    alignment: Alignment.topLeft,
                    margin: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${product.nameProduct}',
                          textAlign: TextAlign.left,
                          maxLines: 2,
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w800,
                              color: Theme.of(context).iconTheme.color,
                              fontSize: 15.0),
                        ),
                        // RatingBar.builder(
                        //   itemSize: 12,
                        //   initialRating: 3,
                        //   minRating: 1,
                        //   direction: Axis.horizontal,
                        //   allowHalfRating: true,
                        //   itemCount: 5,
                        //   itemBuilder: (context, _) => Icon(
                        //     Icons.star,
                        //     color: Colors.amber,
                        //   ),
                        // onRatingUpdate: (rating) {
                        //   print(rating);
                        // },
                        // ),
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
                                ? '${product.productsWithPrice!.reelPrice} ' +
                                    'Dh'.tr
                                : "",
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context)
                                    .textTheme
                                    .headline3!
                                    .color,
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
      if (controller.popularProducts.isEmpty) {
        return Container();
      }
      return Column(
        children: [
          kSpaceVert15,
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20.0),
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  child: Container(
                    child: Text("The most popular".tr,
                        style: Theme.of(context).textTheme.headline2),
                  ),
                ),
                InkWell(
                  onTap: () {
                    controller.page.value = 1;
                    controller.getPopularProducts(controller.page.value);
                    Navigator.push(
                        context,
                        PageTransition(
                          type: PageTransitionType.leftToRight,
                          duration: Duration(milliseconds: 600),
                          child: ListPopularProducts(),
                        ));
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
          kSpaceVert15,
          Container(
            height: 290,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.5),
              borderRadius: const BorderRadius.all(Radius.circular(20)),
            ),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemCount: controller.popularProducts.length,
              itemBuilder: buildProducts,
            ),
          )
        ],
      );
    });
  }
}
