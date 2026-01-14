import 'package:auto_animated/auto_animated.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/models/cart.dart';
import 'package:tawdaw/screens/buyer/Products/view/products_screen.dart';

import '../../../../Routes/app_routes.dart';
import '../../../../models/Products.dart';
import '../../../../services/auth_service.dart';
import '../../../../widgets/CachedNetworkImage.dart';
import '../../Categories/controller/categories_controller.dart';
import '../../../../widgets/product_image.dart';
import '../../../../widgets/ratingBar.dart';
import '../../../../widgets/spaces.dart';
import '../../../../widgets/tawdawappbar.dart';
import '../../Categories/widget/SousCategoryTabView.dart';
import '../../Categories/widget/all_categoryProducts.dart';
import '../../cart/controller/cart_controller.dart';
import '../controller/Product_controller.dart';

class ProductsScreenList extends GetView<ProductsController> {
  int? sousCategoryId;

  ProductsScreenList({key, this.sousCategoryId});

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
                controller: controller.allProductBySubCatescrollController,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                        margin:
                            EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: TawDawAppBar(leading: true)),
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
  final CategoriesController categoriesController =
      Get.put(CategoriesController());
  var qte = 1;

  ProductsBuilder({key});
  @override
  Widget build(BuildContext context) {
    final scrollController = ScrollController();
    Widget buildAnimatedItem(
      BuildContext context,
      int index,
      Animation<double> animation,
    ) {
      Product product = controller.allConfirmedProductsBySubCategory[index];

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
                        if (product.media!.isEmpty || product.media! == null) {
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
                            margin: const EdgeInsets.symmetric(
                                horizontal: 5.0, vertical: 5.0),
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
                                              Text(
                                                product.productsWithPrice !=
                                                            null &&
                                                        product.productsWithPrice!
                                                                .reelPrice !=
                                                            "0.00"
                                                    ? '${product.productsWithPrice!.reelPrice} Dh'
                                                    : "",
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                    fontFamily: "Poppins",
                                                    fontWeight: FontWeight.w700,
                                                    color: Theme.of(context)
                                                        .iconTheme
                                                        .color,
                                                    fontSize: 15.0),
                                              ),
                                              kSpaceHor10,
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
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          // RatingBarWidget(
                                          //   qteStock: controller
                                          //       .allConfirmedProducts[index]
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

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SousCategoriesTabsView(
          index: categoriesController.SelectedSousCategory.value,
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            "Products".tr,
            style: TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w600,
              fontSize: 25,
              color: Theme.of(context).iconTheme.color,
            ),
          ),
        ),
        Obx(() {
          var isLoading = controller.isLoading.value;

          if (controller.allConfirmedProductsBySubCategory.isEmpty) {
            return Container(
                alignment: Alignment.center,
                margin: EdgeInsets.only(top: 100),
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
          return Container(
            child: CustomScrollView(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              slivers: <Widget>[
                LiveSliverGrid(
                  // And attach root sliver scrollController to widgets
                  visibleFraction: 0.2, controller: scrollController,
                  itemCount:
                      controller.allConfirmedProductsBySubCategory.length,
                  itemBuilder: buildAnimatedItem,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, mainAxisExtent: 220.0),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}






      //  PopupMenuButton<String>(
      //                       icon: Row(
      //                         children: [
      //                           Text(
      //                             "Trier par",
      //                             style: TextStyle(
      //                               fontFamily: "Poppins",
      //                               fontWeight: FontWeight.w600,
      //                               color: Theme.of(context).iconTheme.color,
      //                               fontSize: 15.0,
      //                             ),
      //                           ),
      //                           Icon(
      //                             Icons.arrow_drop_down,
      //                             color: Theme.of(context).iconTheme.color,
      //                           ),
      //                         ],
      //                       ),
      //                       onSelected: (value) {
                             
      //                           controller.selectedMenu.value = value;
                            
      //                       },
      //                       itemBuilder: (BuildContext context) {
      //                         return {'Latest', 'Earliest'}
      //                             .map((String choice) => PopupMenuItem<String>(
      //                                   value: choice,
      //                                   child: Row(
      //                                     children: [
      //                                       choice == controller.selectedMenu.value
      //                                           ? const Icon(
      //                                               Icons.check,
      //                                               size: 15,
      //                                             )
      //                                           : Container(),
      //                                       kSpaceHor10,
      //                                       Text(
      //                                         choice,
      //                                         style: TextStyle(
      //                                           fontFamily: "Poppins",
      //                                           fontWeight: FontWeight.w600,
      //                                           color: Theme.of(context)
      //                                               .iconTheme
      //                                               .color,
      //                                           fontSize: 15.0,
      //                                         ),
      //                                       ),
      //                                     ],
      //                                   ),
      //                                 ))
      //                             .toList();
      //                       },
      //                     ),