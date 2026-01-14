import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:get/get.dart';
import 'package:tawdaw/models/Products.dart';
import 'package:tawdaw/models/cart.dart';
import 'package:tawdaw/models/cartProduct.dart';
import 'package:tawdaw/screens/buyer/cart/controller/cart_controller.dart';

import '../../Products/controller/Product_controller.dart';

class QuantityProduct extends GetView<ProductsController> {
  CartController cartController = Get.find();
  CartProduct? productQte;
  bool? fromCart;
  QuantityProduct(CartProduct cartProduct, bool bool) {
    // cartController.qtetextEditingController.text =
    //     cartController.qte.value.toString();

    productQte = cartProduct;
    fromCart = bool;

    // cartProduct.quantity.value =
    //     int.parse(cartController.qtetextEditingController.text);
  }
  TextEditingController cont = TextEditingController(text: '1');
  @override
  Widget build(BuildContext context) {
    // if (fromCart == false) {
    //   controller.product.value = productQte!;
    // }

    return Obx(() {
      var qte = productQte!.quantity!.value;
      productQte!.filedController!.text =
          productQte!.quantity!.value.toString();

      return Row(
        children: [
          Expanded(
            child: IconButton(
              onPressed: () {
                print("aaaaaaaaaaaaaaaaaa" + qte.toString());
                if (qte > 1) {
                  if (fromCart == false) {
                    qte--;
                    cont.text = qte.toString();

                    controller.product.value.quantity!.value = qte;
                    productQte!.filedController!.text =
                        controller.product.value.quantity!.value.toString();
                  } else {
                    qte--;
                    cont.text = qte.toString();

                    productQte!.filedController!.text = qte.toString();

                    cartController.changeQte(
                        productQte, productQte!.filedController!.text);
                  }
                }
              },
              icon: Icon(Icons.indeterminate_check_box_rounded),
            ),
          ),
          Container(
            width: 60,
            child: TextField(
              controller: cont,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black, // Set the text color to black
              ),
              // decoration: InputDecoration(
              //     hintText: productQte!.quantity!.value.toString()),
              onChanged: (value) {
                // cartController.qte.value =
                // int.parse(cartController.qtetextEditingController.text);
                productQte!.filedController!.text = cont.text;
                if (fromCart == false) {
                  controller.product.value.quantity!.value =
                      int.parse(productQte!.filedController!.text);
                } else {
                  qte = int.parse(productQte!.filedController!.text);

                  cartController.changeQte(
                      productQte, productQte!.filedController!.text);
                }
              },
            ),
          ),
          // Obx(() {
          //     return TextField(controller: controller.qtetextEditingController,
          //     keyboardType: TextInputType.number,

          //     );
          //     //  Text(
          //     //   "${controller.qte.value}",
          //     //   style: TextStyle(
          //     //     fontFamily: "Poppins",
          //     //   ),
          //     // );
          //   }
          // ),
          Expanded(
            child: IconButton(
              onPressed: () {
                print("bbbbbbbbbbbbbbbbbb" + qte.toString());

                if (fromCart == false) {
                  qte++;
                  cont.text = qte.toString();
                  controller.product.value.quantity!.value = qte;
                  productQte!.filedController!.text =
                      controller.product.value.quantity!.value.toString();
                } else {
                  qte++;
                  cont.text = qte.toString();
                  productQte!.filedController!.text = qte.toString();
                  cartController.changeQte(
                      productQte, productQte!.filedController!.text);
                }
              },
              icon: Icon(Icons.add_box),
            ),
          ),
        ],
      );
    });
  }
}
