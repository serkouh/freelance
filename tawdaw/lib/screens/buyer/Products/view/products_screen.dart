import 'package:carousel_indicator/carousel_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/models/Products.dart';
import 'package:tawdaw/screens/buyer/Messages/view/message_detail.dart';
import 'package:tawdaw/utils/utils.dart';

import '../../../../../utils/assets.dart';
import '../../../../../widgets/spaces.dart';
import '../../../../models/cartProduct.dart';
import '../../../../routes/app_routes.dart';
import '../../../../services/auth_service.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/size.dart';
import '../../Compte/controller/command_controller.dart';
import '../../Compte/view/Command/OrderScreen.dart';
import '../../cart/controller/cart_controller.dart';
import '../../cart/widgets/quantityCart.dart';
import '../controller/Product_controller.dart';
import '../widgets/QuantityProduct.dart';
import '../widgets/expandedButton.dart';

class ProductScreen extends GetView<ProductsController> {
  final CartController cartController = Get.find();
  final CommandController commandController = Get.put(CommandController());
  var qte = 1.obs;
  ProductScreen({
    key,
    // this.product_name,
    // this.productsWithPrice,
    // this.qteStock,
    // this.freeShipping,
    // this.media,
    required this.product,
  });

  final Product product;
  // final List<Media>? media;
  // final ProductsWithPrice? productsWithPrice;

  // final int? qteStock;
  // final String? freeShipping;
  @override
  Widget build(BuildContext context) {
    print("name: " + product.nameProduct.toString());
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 62, 86, 108),

        // floatingActionButton: FloatingActionButton(
        //   onPressed: () {
        //     Utils.sendPictureToWhatsApp(context, product!);
        //   },
        //   child: Image.asset(whatsapp),
        // ),
        bottomNavigationBar: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 1,
                  child: Container(
                      margin: const EdgeInsets.symmetric(),
                      child: GestureDetector(
                          onTap: () {
                            Utils.sendPictureToWhatsApp(context, product);
                          },
                          child: Image.asset(whatsapp))),
                ),
                Expanded(
                  flex: 2,
                  child: ExpandedButton(
                      title: "Chat",
                      iconBotton: Icons.chat,
                      onPressed: () {
                        if (Get.find<AuthService>()
                                .user
                                .value
                                .token
                                .toString() !=
                            "null") {
                          Navigator.push(
                              context,
                              PageTransition(
                                  type: PageTransitionType.leftToRight,
                                  duration: Duration(milliseconds: 1000),
                                  child: MessagesDetail(
                                    title: "omar",
                                  )));
                        }
                        if (Get.find<AuthService>()
                                .user
                                .value
                                .token
                                .toString() ==
                            "null") {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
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
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Get.offNamed(Routes.LOGIN);
                                      },
                                      icon: Icon(Icons
                                          .login), // Icône pour le bouton 'Connect'
                                      label: Text('Login'
                                          .tr), // Texte du bouton 'Connect'
                                      style: ElevatedButton.styleFrom(
                                        primary: Colors.blue[
                                            900], // Couleur de fond du bouton
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              10), // Bord arrondi
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 20,
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Get.offNamed(Routes.REGISTER);
                                      },
                                      icon: Icon(Icons
                                          .person_add), // Icône pour le bouton 'Create an Account'
                                      label: Text('Register'
                                          .tr), // Texte du bouton 'Create an Account'
                                      style: ElevatedButton.styleFrom(
                                        primary: Colors.green[
                                            900], // Couleur de fond du bouton
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              10), // Bord arrondi
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }
                      }),
                ),
                Expanded(
                  flex: 4,
                  child: ExpandedButton(
                      title: product.productsWithPrice != null
                          ? "Ajouter au panier"
                          : "Demande devis",
                      iconBotton: Icons.card_travel,
                      onPressed: () {
                        if (Get.find<AuthService>()
                                .user
                                .value
                                .token
                                .toString() ==
                            "null") {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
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
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Get.offNamed(Routes.LOGIN);
                                      },
                                      icon: Icon(Icons
                                          .login), // Icône pour le bouton 'Connect'
                                      label: Text('Login'
                                          .tr), // Texte du bouton 'Connect'
                                      style: ElevatedButton.styleFrom(
                                        primary: Colors.blue[
                                            900], // Couleur de fond du bouton
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              10), // Bord arrondi
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 20,
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Get.offNamed(Routes.REGISTER);
                                      },
                                      icon: Icon(Icons
                                          .person_add), // Icône pour le bouton 'Create an Account'
                                      label: Text('Register'
                                          .tr), // Texte du bouton 'Create an Account'
                                      style: ElevatedButton.styleFrom(
                                        primary: Colors.green[
                                            900], // Couleur de fond du bouton
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              10), // Bord arrondi
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        } else if (product.productsWithPrice != null) {
                          if (Get.find<AuthService>()
                                  .user
                                  .value
                                  .token
                                  .toString() ==
                              "null") {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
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
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Get.offNamed(Routes.LOGIN);
                                        },
                                        icon: Icon(Icons
                                            .login), // Icône pour le bouton 'Connect'
                                        label: Text('Login'
                                            .tr), // Texte du bouton 'Connect'
                                        style: ElevatedButton.styleFrom(
                                          primary: Colors.blue[
                                              900], // Couleur de fond du bouton
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                                10), // Bord arrondi
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 20,
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Get.offNamed(Routes.REGISTER);
                                        },
                                        icon: Icon(Icons
                                            .person_add), // Icône pour le bouton 'Create an Account'
                                        label: Text('Register'
                                            .tr), // Texte du bouton 'Create an Account'
                                        style: ElevatedButton.styleFrom(
                                          primary: Colors.green[
                                              900], // Couleur de fond du bouton
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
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
                            cartController.addToCart(product,
                                controller.product.value.quantity!.value);
                          }
                          // Get.toNamed(Routes.ORDER_SCREEN,
                          //     arguments: RouteSettings(arguments: {
                          //       "product": product,
                          //       "qte": controller.qte.value,
                          //     }));
                          // commandController.getPayementModeId();
                          // commandController.getDeliveryModeId();
                        } else {
                          controller.askForDevis(product);
                        }
                      }),
                ),
              ],
            )),
        // appBar: MyAppBar(
        //   title: "${ product_name}",
        //   leading: true,
        // ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40))),
          child: SingleChildScrollView(
            child: Stack(
              children: [
                ProductBuilder(
                  product: product,

                  // productsWithPrice: productsWithPrice,
                  // qteStock: qteStock,
                  // freeShipping: freeShipping,
                  // media: media,
                ),
                Container(
                  alignment: Alignment.topRight,
                  child: RawMaterialButton(
                    onPressed: () async {
                      Get.focusScope?.unfocus();

                      Navigator.pop(context);
                    },
                    elevation: 10.0,
                    fillColor: Theme.of(context).hoverColor,
                    padding: const EdgeInsets.all(7.0),
                    shape: const CircleBorder(),
                    child: const Icon(
                      Icons.close,
                      size: 30.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProductBuilder extends GetView<ProductsController> {
  ProductBuilder({
    key,
    // this.product_name,
    // this.productsWithPrice,
    // this.qteStock,
    // this.freeShipping,
    // this.media,

    this.product,
  });

  Product? product;
  // final String? product_name;
  // final ProductsWithPrice? productsWithPrice;
  // List<Media>? media;

  // final int? qteStock;
  // final String? freeShipping;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Productimage(media: product!.media),
        kSpaceVert20,
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20.0),
          alignment: Alignment.topLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (Get.find<AuthService>().user.value.token.toString() != "null")
                Container(
                  child: Obx(() {
                    var isLoading = controller.isLoading.value;

                    if (product!.productsWithPrice != null) {
                      controller.product.value = CartProduct(
                          id: product!.id!,
                          name: product!.nameProduct!,
                          price: product!.productsWithPrice!.reelPrice!,
                          quantity: 1.obs,
                          media: product!.media,
                          filedController: TextEditingController());
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Row(
                              children: [
                                Text(
                                  product!.productsWithPrice != null &&
                                          product!.productsWithPrice!
                                                  .reelPrice !=
                                              "0.00"
                                      ? '${product!.productsWithPrice!.reelPrice} ' +
                                          'Dh'.tr
                                      : "",
                                  maxLines: 1,
                                  style: TextStyle(
                                      fontFamily: "Poppins",
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context).iconTheme.color,
                                      fontSize: 20.0),
                                ),
                                kSpaceHor10,
                                product!.productsWithPrice != null
                                    ? product!.productsWithPrice!
                                                .virtualPrice ==
                                            null
                                        ? Container()
                                        : Text(
                                            '${product!.productsWithPrice!.virtualPrice} ' +
                                                'Dh'.tr,
                                            maxLines: 1,
                                            style: const TextStyle(
                                                fontFamily: "Poppins",
                                                decoration:
                                                    TextDecoration.lineThrough,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.grey,
                                                fontSize: 12.0),
                                          )
                                    : Container(),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: QuantityProduct(
                                controller.product.value, false),
                          ),
                        ],
                      );
                    }
                    return Container();
                  }),
                ),

              kSpaceVert15,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      '${product!.nameProduct}',
                      style: TextStyle(
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).iconTheme.color,
                          fontSize: 18.0),
                    ),
                  ),
                  Obx(() {
                    return Expanded(
                      flex: 1,
                      child: Container(
                        alignment: Alignment.topRight,
                        child: IconButton(
                            iconSize: 30,
                            onPressed: () {
                              if (!controller.filled.value) {
                                controller.filled.toggle();
                              }

                              controller.addFavoriteProducts(product!);
                            },
                            icon: Icon(
                              controller.filled.value
                                  ? CupertinoIcons.heart_fill
                                  : CupertinoIcons.heart,
                              color: Colors.red,
                            )),
                      ),
                    );
                  })
                ],
              ),
              Text(
                product!.description != null ? '${product!.description}' : "",
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).iconTheme.color,
                    fontSize: 12.0),
              ),
              // RatingBarWidget(
              //   qteStock: product!.qteStock,
              // ),
              kSpaceVert10,
              Text(
                product!.qteStock != null
                    ? 'Qte Stock ${product!.qteStock}'
                    : "",
                maxLines: 1,
                style: const TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w700,
                    color: Colors.green,
                    fontSize: 15.0),
              ),
              kSpaceVert10,
              if (Get.find<AuthService>().user.value.token.toString() == "null")
                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: Text(
                            'Vous n\'êtes pas authentifié',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 16), // Taille de police plus petite
                          ),
                          content: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  Get.offNamed(Routes.LOGIN);
                                },
                                icon: Icon(Icons
                                    .login), // Icône pour le bouton 'Connect'
                                label: Text(
                                    'Login'.tr), // Texte du bouton 'Connect'
                                style: ElevatedButton.styleFrom(
                                  primary: Colors
                                      .blue[900], // Couleur de fond du bouton
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        10), // Bord arrondi
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 20,
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Get.offNamed(Routes.REGISTER);
                                },
                                icon: Icon(Icons
                                    .person_add), // Icône pour le bouton 'Create an Account'
                                label: Text('Register'
                                    .tr), // Texte du bouton 'Create an Account'
                                style: ElevatedButton.styleFrom(
                                  primary: Colors
                                      .green[900], // Couleur de fond du bouton
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        10), // Bord arrondi
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all<Color>(Colors.grey),
                  ),
                  child: Text('voir le prix'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class Productimage extends StatelessWidget {
  final List<Media>? media;

  Productimage({
    Key? key,
    this.media,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return media != null && media!.isNotEmpty
        ? Column(
            children: [
              Container(
                height: MediaQuery.of(context).size.height / 1.8,
                width: double.infinity,
                child: PageView.builder(
                  itemCount: media!.length,
                  itemBuilder: (context, index) {
                    return Image.network(
                      media![index].originalUrl ?? "",
                      fit: BoxFit.cover,
                    );
                  },
                  onPageChanged: (index) {
                    // Handle page change if needed
                  },
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              CarouselIndicator(
                activeColor: Theme.of(context).iconTheme.color!,
                color: Colors
                    .grey, // Set your desired color for inactive indicators
                count: media!.length,
                index:
                    0, // Set the initial index, you can change this if needed
              ),
            ],
          )
        : SizedBox
            .shrink(); // If media is null or empty, return an empty SizedBox
  }
}
