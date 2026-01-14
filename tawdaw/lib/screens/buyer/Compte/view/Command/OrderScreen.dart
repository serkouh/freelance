import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tawdaw/screens/buyer/Compte/view/Command/widget/ProcessNavBar.dart';
import 'package:tawdaw/screens/buyer/Compte/view/Command/widget/orderTitle.dart';
import 'package:tawdaw/screens/buyer/Messages/view/requests_screen.dart';
import 'package:tawdaw/widgets/tawdawappbar.dart';

import '../../controller/command_controller.dart';
import '../../../../../widgets/app_bar.dart';
import '../../../../../widgets/spaces.dart';
import '../../../Products/widgets/addtocartButton.dart';
import 'Liverison/LiverisonPart.dart';
import 'Payement/paymentWidget.dart';
import 'confirmation.dart/confirmationPart.dart';

class OrderScreen extends GetView<CommandController> {
  dynamic receivedData = Get.arguments;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: MyAppBar(
          title: "Cancel".tr,
          leading: true,
        ),
        body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Obx(() {
              var isLoading = controller.isLoading.value;
              return Container(
                width: double.infinity,
                height: double.infinity,
                color: Theme.of(context).backgroundColor,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ProcessNavBar(),
                      controller.currentProcessIndex.value == 0
                          ? livrisonWidget()
                          : controller.currentProcessIndex.value == 1
                              ? PaymentsPart(
                                  product: receivedData.arguments["product"],
                                  qte: receivedData.arguments["qte"],
                                )
                              : controller.currentProcessIndex.value == 2
                                  ? ConfirmationWidget(
                                      product:
                                          receivedData.arguments["product"],
                                      qte: receivedData.arguments["qte"],
                                      cartList: receivedData.arguments["qte"])
                                  : Container(),
                      kSpaceVert20,
                    ],
                  ),
                ),
              );
            })),
      ),
    );
  }
}
// class OrderScreen extends StatefulWidget {
//   const OrderScreen({key});

//   @override
//   State<OrderScreen> createState() => _OrderScreenState();
// }

// class _OrderScreenState extends State<OrderScreen> {
//   final CommandController commandController = Get.put(CommandController());

//  }
