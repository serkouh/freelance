// ignore_for_file: unused_import

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:shimmer/shimmer.dart';
import 'package:tawdaw/screens/auth/widgets/custom_auth_input.dart';
import 'package:tawdaw/screens/buyer/cart/controller/cart_controller.dart';
import 'package:tawdaw/widgets/model_bottom_sheet.dart';
import 'package:tawdaw/widgets/spaces.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

import '../../../../Routes/app_routes.dart';
import '../../../../models/Products.dart';
import '../../../../models/cartProduct.dart';
import '../../../../services/TranslationService.dart';
import '../../../../utils/size.dart';
import '../../../../widgets/reusableButton.dart';
import '../../../../widgets/tawdawappbar.dart';
import '../../Compte/controller/command_controller.dart';
import '../../Products/widgets/QuantityProduct.dart';
import '../widgets/quantityCart.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  CartController cartController = Get.put(CartController());
//  var translationService = Get.find<TranslationService>().currentLocale;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).backgroundColor,
        body: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
              color: Theme.of(context).backgroundColor,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20), topRight: Radius.circular(20))),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    padding:
                        const EdgeInsets.only(top: 20, left: 20, right: 20),
                    child: TawDawAppBar()),
                Container(
                  padding: const EdgeInsets.only(
                    top: 20,
                    left: 20,
                    right: 20,
                  ),
                  child: Text("Cart".tr,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.headline2!.color,
                        fontSize: 18.0,
                      )),
                ),
                Body()
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Body extends StatelessWidget {
  Body({key});
  CartController cartController = Get.find();
  final CommandController commandController = Get.put(CommandController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      var isLoading = cartController.isLoading.value;
      if (isLoading == true) {
        return Shimmer.fromColors(
          baseColor: Color.fromARGB(255, 243, 241, 241),
          highlightColor: Color.fromARGB(255, 161, 161, 159),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              for (var i = 0; i < 10; i++)
                Container(
                    height: 90,
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(20)))
            ],
          ),
        );
      }
      if (cartController.cartProducts.isEmpty) {
        return Container(
          alignment: Alignment.bottomCenter,
          height: 300,
          child: Text(
            "There are no products in the cart".tr,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontFamily: "Poppins",
                fontSize: 15.0,
                color: Theme.of(context).iconTheme.color!.withOpacity(0.5),
                fontWeight: FontWeight.w500),
          ),
        );
      }

      if (cartController.cartProducts.isNotEmpty) {
        return Column(
          children: [
            kSpaceVert20,
            ListView.builder(
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                reverse: true,
                itemCount: cartController.cartProducts.length,
                itemBuilder: (context, index) {
                  return CartWidget(index: index);
                }),
            kSpaceVert10,
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 100.0, vertical: 30),
              child: ReusableButton(
                title: 'Checkout',
                onPress: () async {
                  // print(cartController.cartProducts[0].quantity);
                  commandController.getPayementModeId();
                  commandController.getDeliveryModeId();

                  Get.toNamed(Routes.ORDER_SCREEN,
                      arguments: RouteSettings(arguments: {
                        "product": null,
                        "qte": null,
                        "productList": cartController.cartProducts
                      }));
                },
              ),
            )
          ],
        );
      }
      return Container();
    });
  }
}

class CartWidget extends StatefulWidget {
  CartWidget({key, required this.index});

  int index;

  @override
  State<CartWidget> createState() => _CartWidgetState();
}

class _CartWidgetState extends State<CartWidget> {
  CartController cartController = Get.find();

  @override
  Widget build(BuildContext context) {
    // CartProduct product = ;

    return Container(
      width: double.infinity,
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
          color: Theme.of(context).dialogBackgroundColor,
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
          borderRadius: const BorderRadius.all(Radius.circular(20))),
      child: SingleChildScrollView(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              flex: 1,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                    image: DecorationImage(
                        fit: BoxFit.cover,
                        image:
                            cartController.cartProducts[widget.index].media !=
                                    null
                                ? NetworkImage(
                                    "${cartController.cartProducts[widget.index].media![0].originalUrl}",
                                  )
                                : NetworkImage(
                                    "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSNWWw7YGFwtRifylKXzcSmjxVge-1NbfCaCw&usqp=CAU",
                                  )),
                    color: Theme.of(context).backgroundColor,
                    borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(vertical: 20),
                alignment: Alignment.center,
              ),
            ),
            SizedBox(
              width: 5,
            ),
            Expanded(
              flex: 3,
              child: Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Container(
                            margin: const EdgeInsets.only(
                              left: 20,
                              bottom: 10,
                            ),
                            child: Text(
                              "${cartController.cartProducts[widget.index].name}",
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w500,
                                fontSize: 15.0,
                                color: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .color,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            decoration: BoxDecoration(shape: BoxShape.circle),
                            child: IconButton(
                              onPressed: () {
                                // Get.log(cartController.cartProducts[widget.index].id.toString());
                                cartController.removeCartProducts(
                                    cartController
                                        .cartProducts[widget.index].id,
                                    widget.index);

                                // setState(() {
                                // cartController.removeProductFromCart(
                                //     cartController.cartProducts[widget.index]);
                                // });
                              },
                              icon: Icon(
                                Icons.delete_forever,
                                color: Colors.red,
                                size: 25,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: QuantityProduct(
                              cartController.cartProducts[widget.index], true),
                          // QuantityCart(product: cartController.cartProducts[widget.index])
                        ),
                        cartController.cartProducts[widget.index].price != null
                            ? Expanded(
                                child: Container(
                                  alignment: Alignment.topRight,
                                  margin: const EdgeInsets.symmetric(
                                      vertical: 5, horizontal: 5),
                                  child: Text(
                                    "${cartController.cartProducts[widget.index].price}" +
                                        "Dh".tr,
                                    style: TextStyle(
                                      fontFamily: "Poppins",
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15.0,
                                      color: Theme.of(context)
                                          .textTheme
                                          .headline3!
                                          .color,
                                    ),
                                  ),
                                ),
                              )
                            : Container(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fade()
        .moveX(begin: 10, end: 0, duration: const Duration(milliseconds: 1000));
  }
}
