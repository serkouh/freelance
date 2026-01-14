import 'package:auto_animated/auto_animated.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Categories/controller/categories_controller.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/choose_category.dart';
import 'package:tawdaw/screens/buyer/Products/controller/Product_controller.dart';

import '../../../../Routes/app_routes.dart';
import '../../../../models/Products.dart';
import '../../../../models/cart.dart';
import '../../../../services/auth_service.dart';
import '../../../../widgets/CachedNetworkImage.dart';
import '../../../../widgets/product_image.dart';
import '../../../../widgets/ratingBar.dart';
import '../../../../widgets/spaces.dart';
import '../../../../widgets/tawdawappbar.dart';
import '../../Products/view/products_screen.dart';
import '../../cart/controller/cart_controller.dart';

class AllCategoryProducts extends GetView<ProductsController> {
  final CartController cartController = Get.find();
  final CategoriesController categoriesController = Get.find();
  final scrollController = ScrollController();

  AllCategoryProducts({key});

  @override
  Widget build(BuildContext context) {
    var qte = 1;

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
            child: Container(
              child: SingleChildScrollView(
                child: Column(
                  children: [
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
                          Navigator.push(
                              context,
                              PageTransition(
                                type: PageTransitionType.bottomToTop,
                                duration: const Duration(milliseconds: 600),
                                child: ProductScreen(
                                  product: product,
                                ),
                              ));
                          // Get.to(() => ProductScreen(
                          //       product: product,
                          //     ));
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
                                SaledProductImage(
                                  productImage: product.media!.isNotEmpty
                                      ? '${product.media![0].originalUrl}'
                                      : "",
                                ),
                                Container(
                                  padding: const EdgeInsets.only(
                                    left: 10,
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
                                          height: 20,
                                          width: double.infinity,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              if (Get.find<AuthService>()
                                                      .user
                                                      .value
                                                      .token
                                                      .toString() !=
                                                  "null")
                                                Text(
                                                  (product.productsWithPrice !=
                                                              null &&
                                                          product.productsWithPrice!
                                                                  .reelPrice !=
                                                              "0.00")
                                                      ? '${product.productsWithPrice!.reelPrice} Dh'
                                                      : "",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      fontFamily: "Poppins",
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Theme.of(context)
                                                          .iconTheme
                                                          .color,
                                                      fontSize: 15.0),
                                                ),
                                              kSpaceHor10,
                                              if (Get.find<AuthService>()
                                                      .user
                                                      .value
                                                      .token
                                                      .toString() !=
                                                  "null")
                                                Text(
                                                  product.productsWithPrice !=
                                                          null
                                                      ? product.productsWithPrice!
                                                                  .virtualPrice !=
                                                              null
                                                          ? '${product.productsWithPrice!.virtualPrice} Dh'
                                                          : ""
                                                      : "",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      fontFamily: "Poppins",
                                                      decoration: TextDecoration
                                                          .lineThrough,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Theme.of(context)
                                                          .textTheme
                                                          .headline3!
                                                          .color,
                                                      fontSize: 10.0),
                                                ),
                                            ],
                                          ),
                                        ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          // RatingBarWidget(
                                          //   qteStock: controller
                                          //       .allConfirmedProductsByCategory[index]
                                          //       .qteStock,
                                          // ),
                                          RawMaterialButton(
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
                                                            color: Colors.black,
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
                                                                  Routes.LOGIN);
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

                                              // Find the ScaffoldMessenger in the widget tree
                                              // and use it to show a SnackBar.

                                              // cartController.addToCart(CartItem(
                                              //     image:
                                              //         "${product.nameProduct}",
                                              //     name:
                                              //         "${product.nameProduct}",
                                              //     price: "${product.qteStock}",
                                              //     quantity: 1));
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
                                        ],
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

    return SafeArea(
      child: Scaffold(
          body: SingleChildScrollView(
        controller: controller.allCategoryProductscrollController,
        child: Column(
          children: [
            Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: TawDawAppBar(
                  leading: true,
                )),
            Container(
                margin: const EdgeInsets.only(left: 20),
                child: ChooseCategory(title: "All products")),
            kSpaceVert20,
            Obx(() {
              if (controller.allConfirmedProductsByCategory.isEmpty) {
                return Container(
                    alignment: Alignment.center,
                    margin: const EdgeInsets.only(top: 100),
                    child: Text(
                      "There are no products".tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).iconTheme.color,
                          fontSize: 15.0),
                    ));
              }
              return CustomScrollView(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                slivers: <Widget>[
                  LiveSliverGrid(
                    visibleFraction: 0.2,
                    controller: scrollController,
                    itemCount: controller.allConfirmedProductsByCategory.length,
                    itemBuilder: buildAnimatedItem,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, mainAxisExtent: 220.0),
                  ),
                ],
              );
            }),
            controller.isLoading.value
                ? Center(child: CircularProgressIndicator())
                : Container()
          ],
        ),
      )),
    );
  }
}
