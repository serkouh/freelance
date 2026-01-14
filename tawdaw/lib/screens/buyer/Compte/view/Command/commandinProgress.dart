import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:tawdaw/models/Command.dart';
import 'package:tawdaw/screens/buyer/Compte/view/Command/widget/orderTitle.dart';
import 'package:timeline_tile/timeline_tile.dart';

import '../../../../../models/Products.dart';
import '../../../../../models/commandState.dart';
import '../../../../../utils/assets.dart';
import '../../../../../utils/size.dart';
import '../../../../../widgets/spaces.dart';
import '../../../../../widgets/tawdawappbar.dart';
import '../../controller/command_controller.dart';
import 'widget/commandsList.dart';

class CommandInProgress extends GetView<CommandController> {
  CommandInProgress({key, this.cmdType, this.command});
  int? cmdType;
  Command? command;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).backgroundColor,
        appBar: AppBar(
          centerTitle: false,
          leading: IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: Icon(
                Icons.arrow_back_ios,
                color: Color.fromARGB(255, 1, 0, 26),
              )),
          elevation: 0,
          title: Text(
            cmdType == 0
                ? "pinding orders".tr
                : cmdType == 1
                    ? "Confirmed orders".tr
                    : cmdType == 2
                        ? "Closed orders".tr
                        : "Order history".tr,
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: Colors.black,
              fontFamily: "Poppins",
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Container(
              alignment: Alignment.topCenter,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              )),
              child: Column(
                children: [
                  // Container(
                  //     padding:
                  //         const EdgeInsets.only(top: 60, left: 20, right: 10),
                  //     child: TawDawAppBar(
                  //       leading: true,
                  //     )),
                  kSpaceVert20,
                  OrderTitle(
                    command: command,
                  ),
                  Container(
                      padding: const EdgeInsets.only(left: 20, right: 10),
                      child: Column(
                        children: [
                          Obx(() {
                            CommandState cmdState = controller.cmdDetails.value;
                            if (cmdState.commandState == "confirmed") {
                              return Column(
                                children: [
                                  ListView(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    children: [
                                      SizedBox(
                                          height: 150,
                                          child: TimelineTile(
                                            indicatorStyle: IndicatorStyle(
                                                color: cmdState.deliveryState ==
                                                        "pending"
                                                    ? Colors.green
                                                    : Colors.grey,
                                                indicator: Image.asset(
                                                  "$checklist",
                                                ),
                                                height: 80,
                                                width: 80),
                                            beforeLineStyle: LineStyle(
                                                color: cmdState.deliveryState ==
                                                        "pending"
                                                    ? Colors.green
                                                    : Colors.grey,
                                                thickness: 6),
                                            afterLineStyle: LineStyle(
                                                color: Colors.green,
                                                thickness: 6),
                                            isFirst: true,
                                            endChild: OrderWidget(
                                              context,
                                              "Pending".tr,
                                              color: Theme.of(context)
                                                  .iconTheme
                                                  .color,
                                            ),
                                          )),
                                      SizedBox(
                                        height: 150,
                                        child: TimelineTile(
                                            indicatorStyle: IndicatorStyle(
                                                indicator: Image.asset(
                                                  "$box",
                                                  color:
                                                      cmdState.deliveryState ==
                                                              "pending"
                                                          ? Colors.grey
                                                          : null,
                                                ),
                                                height: 80,
                                                width: 80),
                                            beforeLineStyle: LineStyle(
                                                color: Colors.green,
                                                thickness: 6),
                                            afterLineStyle: LineStyle(
                                                color: Colors.green,
                                                thickness: 6),
                                            endChild: OrderWidget(
                                              context,
                                              "Prepared".tr,
                                              color: cmdState.deliveryState ==
                                                      "pending"
                                                  ? Colors.grey
                                                  : Theme.of(context)
                                                      .iconTheme
                                                      .color,
                                            )),
                                      ),
                                      SizedBox(
                                        height: 150,
                                        child: TimelineTile(
                                            indicatorStyle: IndicatorStyle(
                                                indicator: Image.asset(
                                                  "$delivery",
                                                  color:
                                                      cmdState.deliveryState ==
                                                              "prepared"
                                                          ? Colors.grey
                                                          : null,
                                                ),
                                                height: 80,
                                                width: 80),
                                            afterLineStyle: LineStyle(
                                                color: Colors.green,
                                                thickness: 6),
                                            beforeLineStyle: LineStyle(
                                                color: Colors.green,
                                                thickness: 6),
                                            endChild: OrderWidget(
                                              context,
                                              "In transit".tr,
                                              color: cmdState.deliveryState ==
                                                      "prepared"
                                                  ? Colors.grey
                                                  : Theme.of(context)
                                                      .iconTheme
                                                      .color,
                                            )),
                                      ),
                                      SizedBox(
                                        height: 150,
                                        child: TimelineTile(
                                            indicatorStyle: IndicatorStyle(
                                                indicator: Image.asset(
                                                  "$delivered",
                                                  color:
                                                      cmdState.deliveryState ==
                                                              "pending_delivery"
                                                          ? Colors.grey
                                                          : null,
                                                ),
                                                height: 80,
                                                width: 80),
                                            beforeLineStyle: LineStyle(
                                                color: Colors.green,
                                                thickness: 6),
                                            isLast: (cmdState.deliveryState ==
                                                        "canceled" ||
                                                    cmdState.deliveryState ==
                                                        "returned")
                                                ? false
                                                : true,
                                            endChild: OrderWidget(
                                              context,
                                              "Delivered".tr,
                                              color: cmdState.deliveryState ==
                                                      "pending_delivery"
                                                  ? Colors.grey
                                                  : Theme.of(context)
                                                      .iconTheme
                                                      .color,
                                            )),
                                      )
                                    ],
                                  ),
                                  cmdState.deliveryState == "returned"
                                      ? SizedBox(
                                          height: 150,
                                          child: TimelineTile(
                                              indicatorStyle: IndicatorStyle(
                                                  indicator: Container(
                                                    child: Icon(
                                                      Icons.reset_tv_sharp,
                                                      color: Colors.blue,
                                                      size: 70,
                                                    ),
                                                  ),
                                                  height: 80,
                                                  width: 80),
                                              beforeLineStyle: LineStyle(
                                                  color: Colors.blue,
                                                  thickness: 6),
                                              isLast: true,
                                              endChild: OrderWidget(
                                                context,
                                                "Returned ".tr,
                                                color: Theme.of(context)
                                                    .iconTheme
                                                    .color,
                                              )),
                                        )
                                      : Container(),
                                  cmdState.deliveryState == "canceled"
                                      ? SizedBox(
                                          height: 150,
                                          child: TimelineTile(
                                              indicatorStyle: IndicatorStyle(
                                                  indicator: Container(
                                                    child: Icon(
                                                      Icons.close,
                                                      color: Colors.red,
                                                      size: 70,
                                                    ),
                                                  ),
                                                  height: 80,
                                                  width: 80),
                                              beforeLineStyle: LineStyle(
                                                  color:
                                                      cmdState.deliveryState !=
                                                              "canceled"
                                                          ? Colors.red
                                                          : Colors.grey,
                                                  thickness: 6),
                                              isLast: true,
                                              endChild: OrderWidget(
                                                context,
                                                "canceled".tr,
                                                color: Colors.red,
                                              )),
                                        )
                                      : Container()
                                ],
                              );
                            }
                            if (cmdState.commandState == "not_confirmed") {
                              return Center(
                                child: Container(
                                  margin: EdgeInsets.symmetric(vertical: 20),
                                  child: Text(
                                    "Your order is still unconfirmed".tr,
                                    style: TextStyle(
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15.0,
                                        color: Colors.red
                                        //  fontSize: 15,
                                        ),
                                  ),
                                ),
                              );
                            }

                            if (cmdState.commandState == "pending") {
                              return Center(
                                child: Container(
                                  margin: EdgeInsets.symmetric(vertical: 20),
                                  child: Text(
                                    "Your order is still in pending".tr,
                                    style: TextStyle(
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15.0,
                                        color: Colors.red
                                        //  fontSize: 15,
                                        ),
                                  ),
                                ),
                              );
                            }

                            return Shimmer.fromColors(
                              baseColor: Color.fromARGB(255, 243, 241, 241),
                              highlightColor:
                                  Color.fromARGB(255, 161, 161, 159),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(20),
                                    child: Text(
                                      "Orders".tr,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 15.0,
                                          color: Theme.of(context)
                                              .textTheme
                                              .headline1!
                                              .color),
                                    ),
                                  ),
                                  for (var i = 0; i < 10; i++)
                                    Container(
                                        height: 70,
                                        width: double.infinity,
                                        margin: EdgeInsets.symmetric(
                                            horizontal: 20, vertical: 10),
                                        decoration: BoxDecoration(
                                            color: Colors.amber,
                                            borderRadius:
                                                BorderRadius.circular(20)))
                                ],
                              ),
                            );
                          }),
                          TotalPriceWidget(command: command),
                          kSpaceVert20,
                        ],
                      ))
                ],
              )),
        ));
  }
}

class TotalPriceWidget extends StatelessWidget {
  TotalPriceWidget({key, this.command});
  Command? command;

  @override
  Widget build(BuildContext context) {
    List<CmdProduct>? product = command!.cmdProducts;

    var totalValue = command!.price;
    int decimalPlaces = 2;
    String totalValue4figures =
        double.parse(totalValue!).toStringAsFixed(decimalPlaces);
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
                ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: product!.length,
                  itemBuilder: (context, index) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Container(
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              "${product[index].product!.nameProduct}",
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
                        //  Expanded(
                        //   flex: 1,
                        //   child: Container(
                        //     alignment: Alignment.topRight,
                        //     child: Text(
                        //       "${product[index].product!.} ""Dh".tr,
                        //       textAlign: TextAlign.left,
                        //       style: TextStyle(
                        //           fontFamily: "Poppins",
                        //           fontWeight: FontWeight.w600,
                        //           fontSize: 13.0,
                        //           color: Theme.of(context).iconTheme.color
                        //           //  fontSize: 15,
                        //           ),
                        //     ),
                        //   ),
                        // ),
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
                        ("0" " Dh".tr),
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
                    Container(
                      alignment: Alignment.topLeft,
                      child: Text(
                        "${totalValue4figures}Dh",
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w700,
                            fontSize: 15.0,
                            color: Color.fromARGB(255, 10, 164, 54)

                            //  fontSize: 15,
                            ),
                      ),
                    ),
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
