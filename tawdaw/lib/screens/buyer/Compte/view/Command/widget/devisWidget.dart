import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tawdaw/models/cart.dart';
import 'package:tawdaw/models/cartProduct.dart';

import '../../../../../../models/Products.dart';
import '../../../controller/command_controller.dart';

class DevisWidget extends StatelessWidget {
  DevisWidget(
      {key,
      this.listProduct,
      this.deliveryId,
      this.paymenyId,
      this.product,
      this.qte});
  List<CartProduct>? listProduct;
  int? deliveryId;
  int? paymenyId;
  Product? product;
  int? qte;

  CommandController commandController = Get.put(CommandController());

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(15),
      width: MediaQuery.of(context).size.width,
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color.fromARGB(255, 231, 227, 227),
            spreadRadius: 4,
            blurRadius: 7,
            offset: Offset(1, 1),
          )
        ],
        color: Color.fromARGB(235, 255, 255, 255),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
          bottomRight: Radius.circular(10),
          bottomLeft: Radius.circular(10),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                product != null
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Container(
                              alignment: Alignment.bottomLeft,
                              child: Text(
                                "${product!.nameProduct}",
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12.0,
                                    color: Theme.of(context).iconTheme.color
                                    //  fontSize: 15,
                                    ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Container(
                              alignment: Alignment.topRight,
                              child: Text(
                                "${double.parse(product!.productsWithPrice!.reelPrice!).toStringAsFixed(2)} " +
                                    "Dh".tr +
                                    " x $qte",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.0,
                                    color: Theme.of(context).iconTheme.color
                                    //  fontSize: 15,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: listProduct!.length,
                        itemBuilder: (context, index) {
                          CartProduct product = listProduct![index];
                          // int price = product.productsWithPrice!.reelPrice!.toInt();
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 4,
                                child: Container(
                                  child: Text(
                                    "${product.name}",
                                    textAlign: TextAlign.start,
                                    maxLines: 1,
                                    style: TextStyle(
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w500,
                                        fontSize: 12.0,
                                        color: Theme.of(context).iconTheme.color
                                        //  fontSize: 15,
                                        ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Container(
                                  child: Text(
                                    "${double.parse(product.price!).toStringAsFixed(2)}  " +
                                        "Dh".tr +
                                        " x ${product.quantity}",
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.0,
                                        color: Theme.of(context).iconTheme.color
                                        //  fontSize: 15,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        "Delivery".tr,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                            fontSize: 12.0,
                            color: Color.fromARGB(255, 209, 158, 4)
                            //  fontSize: 15,
                            ),
                      ),
                    ),
                    Container(
                      alignment: Alignment.topLeft,
                      child: Text(
                        "0 " + "Dh".tr,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w600,
                            fontSize: 14.0,
                            color: Color.fromARGB(255, 209, 158, 4)

                            //  fontSize: 15,
                            ),
                      ),
                    ),
                  ],
                ),
                Divider(
                  color: Colors.grey,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        "Total".tr,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                            fontSize: 12.0,
                            color: Color.fromARGB(255, 10, 164, 54)

                            //  fontSize: 15,
                            ),
                      ),
                    ),
                    Obx(() {
                      double totalOfSingleProduct = product != null
                          ? (double.parse(
                                  product!.productsWithPrice!.reelPrice!) *
                              qte!.toDouble())
                          : 0.0;
                      listProduct != null
                          ? commandController.calculateTotal(listProduct!)
                          : null;
                      var totalCartValue = commandController.total.value;
                      int decimalPlaces = 2;
                      double totalValue4figures = double.parse(product != null
                          ? totalOfSingleProduct.toStringAsFixed(decimalPlaces)
                          : totalCartValue.toStringAsFixed(decimalPlaces));
                      // print(totalValue);

                      return Container(
                        alignment: Alignment.topLeft,
                        child: Text(
                          "${paymenyId == 1 ? (totalValue4figures - 20.00).toStringAsFixed(2) : totalValue4figures.toStringAsFixed(2)} " +
                              "Dh".tr,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w700,
                              fontSize: 15.0,
                              color: Color.fromARGB(255, 10, 164, 54)

                              //  fontSize: 15,
                              ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
