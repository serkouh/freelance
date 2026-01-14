import 'package:auto_animated/auto_animated.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/models/cart.dart';
import 'package:tawdaw/models/souCategories.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/CategoriesTabsView.dart';
import 'package:tawdaw/screens/buyer/Products/view/products_screen.dart';
import 'package:tawdaw/screens/buyer/Products/widgets/addtocartButton.dart';

import '../../../../../Routes/app_routes.dart';
import '../../../../../models/Products.dart';
import '../../../../../services/auth_service.dart';
import '../../../../../widgets/CachedNetworkImage.dart';
import '../../../Categories/controller/categories_controller.dart';
import '../../../../../widgets/product_image.dart';
import '../../../../../widgets/ratingBar.dart';
import '../../../../../widgets/spaces.dart';
import '../../../../../widgets/tawdawappbar.dart';
import '../../../Products/controller/Product_controller.dart';
import '../../../cart/controller/cart_controller.dart';

class ListBestPromotionProduct extends GetView<ProductsController> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                  color: Theme.of(context).backgroundColor,
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20))),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                        margin:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: TawDawAppBar(leading: true)),
                    Container(
                      margin: const EdgeInsets.only(left: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Promotions".tr,
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                              color: Theme.of(context).iconTheme.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    kSpaceVert20,
                    ProductsBuilder()
                  ],
                ),
              ),
            )),
      ),
    );
  }
}

class ProductsBuilder extends GetView<ProductsController> {
  final CartController cartController = Get.put(CartController());

  @override
  Widget build(BuildContext context) {
    var qte = 1;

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
                  children: [
                    InkWell(
                      onTap: () {
                        Get.log(product.media.toString());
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
                      child: Stack(
                        children: [
                          Container(
                            margin:
                                const EdgeInsets.symmetric(horizontal: 10.0),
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
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      alignment: Alignment.center,
                                      child: SaledProductImage(
                                        productImage: (product
                                                .media!.isNotEmpty)
                                            ? '${product.media![0].originalUrl}'
                                            : "",
                                      ),
                                    ),
                                    product.productsWithPrice != null
                                        ? Container(
                                            alignment: Alignment.topRight,
                                            child: RawMaterialButton(
                                              constraints: const BoxConstraints(
                                                  minWidth: 30.0,
                                                  minHeight: 36.0),
                                              onPressed: () async {
                                                if (Get.find<AuthService>()
                                                        .user
                                                        .value
                                                        .token
                                                        .toString() ==
                                                    "null") {
                                                  showDialog(
                                                    context: context,
                                                    builder:
                                                        (BuildContext context) {
                                                      return AlertDialog(
                                                        title: Text(
                                                          'Vous n\'êtes pas authentifié',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              fontSize:
                                                                  16), // Taille de police plus petite
                                                        ),
                                                        content: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceEvenly,
                                                          children: [
                                                            ElevatedButton.icon(
                                                              onPressed: () {
                                                                Get.offNamed(
                                                                    Routes
                                                                        .LOGIN);
                                                              },
                                                              icon: Icon(Icons
                                                                  .login), // Icône pour le bouton 'Connect'
                                                              label: Text('Login'
                                                                  .tr), // Texte du bouton 'Connect'
                                                              style:
                                                                  ElevatedButton
                                                                      .styleFrom(
                                                                primary: Colors
                                                                        .blue[
                                                                    900], // Couleur de fond du bouton
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10), // Bord arrondi
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width: 20,
                                                            ),
                                                            ElevatedButton.icon(
                                                              onPressed: () {
                                                                Get.offNamed(Routes
                                                                    .REGISTER);
                                                              },
                                                              icon: Icon(Icons
                                                                  .person_add), // Icône pour le bouton 'Create an Account'
                                                              label: Text('Register'
                                                                  .tr), // Texte du bouton 'Create an Account'
                                                              style:
                                                                  ElevatedButton
                                                                      .styleFrom(
                                                                primary: Colors
                                                                        .green[
                                                                    900], // Couleur de fond du bouton
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10), // Bord arrondi
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  );
                                                } else {
                                                  cartController.addToCart(
                                                      product, qte);
                                                }
                                              },
                                              elevation: 10.0,
                                              fillColor: const Color.fromARGB(
                                                  255, 237, 81, 7),
                                              shape: const CircleBorder(),
                                              child: const Icon(
                                                Icons.add,
                                                size: 25.0,
                                                color: Colors.white,
                                              ),
                                            ),
                                          )
                                        : Container(),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  margin: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(15))),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 30,
                                        child: Text(
                                          '${product.nameProduct}',
                                          style: TextStyle(
                                              fontFamily: "Poppins",
                                              fontWeight: FontWeight.w800,
                                              color: Theme.of(context)
                                                  .iconTheme
                                                  .color,
                                              fontSize: 12.0),
                                        ),
                                      ),
                                      if (Get.find<AuthService>()
                                              .user
                                              .value
                                              .token
                                              .toString() !=
                                          "null")
                                        Container(
                                          width: double.infinity,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                product.productsWithPrice !=
                                                            null &&
                                                        product.productsWithPrice!
                                                                .reelPrice !=
                                                            "0.00"
                                                    ? '${product.productsWithPrice!.reelPrice} ' +
                                                        'Dh'.tr
                                                    : "",
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                    fontFamily: "Poppins",
                                                    fontWeight: FontWeight.w700,
                                                    color: Theme.of(context)
                                                        .iconTheme
                                                        .color,
                                                    fontSize: 12.0),
                                              ),
                                              kSpaceHor10,
                                              Text(
                                                product.productsWithPrice !=
                                                        null
                                                    ? product.productsWithPrice!
                                                                .virtualPrice !=
                                                            null
                                                        ? '${product.productsWithPrice!.virtualPrice} ' +
                                                            'Dh'.tr
                                                        : ""
                                                    : "",
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                    fontFamily: "Poppins",
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                    fontWeight: FontWeight.w600,
                                                    color: Theme.of(context)
                                                        .textTheme
                                                        .headline3!
                                                        .color,
                                                    fontSize: 10.0),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
      );
    }

    ScrollController scrollController = ScrollController();

    // For example wrap with fade transition
    return Column(
      children: [
        Obx(() {
          // var isLoading = controller.isLoading.value;
          // if (isLoading) {
          //   return CircularProgressIndicator();
          // }
          if (controller.bestPromotedProducts.isEmpty) {
            return Container(
                alignment: Alignment.center,
                margin: EdgeInsets.only(top: 100),
                child: Text(
                  "There is no products".tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).iconTheme.color,
                      fontSize: 15.0),
                ));
          }
          return Column(
            children: [
              Container(
                child: CustomScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  slivers: <Widget>[
                    LiveSliverGrid(
                      // And attach root sliver scrollController to widgets
                      visibleFraction: 0.2,
                      controller: scrollController,
                      itemCount: controller.bestPromotedProducts.length,
                      itemBuilder: buildAnimatedItem,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3, mainAxisExtent: 180.0),
                    ),
                  ],
                ),
              ),
              controller.isLoading.value
                  ? Container(
                      alignment: Alignment.center,
                      child: CircularProgressIndicator())
                  : SizedBox()
            ],
          );
        }),
      ],
    );
  }
}
