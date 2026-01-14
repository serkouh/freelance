import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../Repositories/cart_repository.dart';
import '../../../../models/Products.dart';
import '../../../../models/cart.dart';
import '../../../../models/cartProduct.dart';
import '../../../../utils/utils.dart';

class CartController extends GetxController {
  @override
  void onInit() {
    // TODO: implement initState
    super.onInit();
    cartProducts.value = [];
    getCartProducts();
  }

  TextEditingController qtetextEditingController = TextEditingController();

  var isLoading = false.obs;
  // List<CartItem> cartItems = [].cast<CartItem>();
  var page = 1.obs;
  var qte = 1.obs;
  var cartProducts = <CartProduct>[].obs;
  CartController() {
    cartRepository = CartRepository();
  }
  CartRepository? cartRepository;
  Future<int?> addToCart(Product product, int qteProduct) async {
    try {
      isLoading(true);
      // cartItems.add(item);

      var returnedStatusCode =
          await cartRepository!.addToCart(product, qteProduct);

      if (returnedStatusCode == 200) {
        final snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Product added to shopping cart'.tr,
            style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                fontSize: 15.0),
          ),
          action: SnackBarAction(
            label: "Cancel".tr,
            onPressed: () {
              // Some code to undo the change.
            },
          ),
        );

        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        getCartProducts();
      }
      if (returnedStatusCode == 422) {
        getCartProducts();

        final snackBar = SnackBar(
          backgroundColor: Color.fromARGB(255, 199, 31, 28),
          content: Text(
            'This product is already into cart'.tr,
            style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                fontSize: 15.0),
          ),
          action: SnackBarAction(
            label: "Cancel".tr,
            onPressed: () {
              // Some code to undo the change.
            },
          ),
        );

        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        cartProducts.value = [];

        getCartProducts();
      }

      // cartItems.add(item);
    } finally {
      isLoading(false);
    }
  }

  void getCartProducts() async {
    try {
      isLoading(true);
      var returnedStatusCode = await cartRepository!.getCartProducts();
      if (returnedStatusCode != null) {
        cartProducts.clear();
        for (Cart item in returnedStatusCode) {
          // if (cartProducts.contains(item.productdetails!.product!.id)) {
          //   var index = cartProducts.indexWhere(
          //       (element) => element.id == item.productdetails!.product!.id);

          //   cartProducts.removeAt(index);
          // }

          //
          cartProducts.add(
            CartProduct(
                id: int.parse(item.productdetails!.product!.id.toString()),
                name: item.productdetails!.product!.nameProduct!,
                quantity: int.parse(item.qte.toString()).obs,
                media: item.productdetails!.product!.media,
                price: item.productdetails!.reelPrice.toString(),
                filedController: TextEditingController()),
          );
        }
      }
    } finally {
      isLoading(false);
    }
  }

  void changeQte(product, qte) async {
    try {
      // cartItems.add(item);
      var returnedStatusCode = await cartRepository!.changeQte(product, qte);

      if (returnedStatusCode == 200) {
        getCartProducts();
      }

      // cartItems.add(item);
    } catch (e) {
      Get.log(e.toString());
    } finally {}
  }

  removeCartProducts(id, index) async {
    try {
      var fechedProductsList = await cartRepository!.removeProductCart(id);

      if (fechedProductsList == 200) {
        cartProducts.removeAt(index);
        // final snackBar = SnackBar(
        //   backgroundColor: Colors.green,
        //   content: Text(
        //     'Product removed successfully'.tr,
        //     style: TextStyle(
        //         fontFamily: "Poppins",
        //         fontWeight: FontWeight.w600,
        //         fontSize: 15.0),
        //   ),
        //   action: SnackBarAction(
        //     label: "Cancel".tr,
        //     onPressed: () {
        //       // Some code to undo the change.
        //     },
        //   ),
        // );
        // ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        cartProducts.value = [];

        getCartProducts();
      }
    } catch (e) {
      // Get.showSnackbar(Utils.ErrorSnackBar(message: e.toString()));
    }
  }

  addQte(qte) {
    if (qte > 1) {
      qte - 1;
      print(qte);

      // qtetextEditingController.text = qte.value.toString();
    }
  }

  decrumentQte(qte) {
    qte + 1;

    print(qte);
    // qtetextEditingController.text = qte.value.toString();
  }
}
