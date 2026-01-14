import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tawdaw/models/cart.dart';
import 'package:tawdaw/screens/buyer/cart/controller/cart_controller.dart';

import '../../../../Repositories/commands_repository.dart';
import '../../../../models/Command.dart';
import '../../../../models/cartProduct.dart';
import '../../../../models/commandState.dart';
import '../../../../models/delivery.dart';
import '../../../../models/payment.dart';
import '../../../../utils/utils.dart';
import '../../Products/controller/Product_controller.dart';

class CommandController extends GetxController {
  // final ProductsController productsController = Get.put(ProductsController());
  CartController cartController = Get.put(CartController());

  var currentProcessIndex = 0.obs;
  var SelectedSousCategory = 0.obs;
  var isLoading = false.obs;
  var page = 1.obs;
  var allcommandsList = [].obs;
  var allBuyerCommandsHistory = [].obs;
  var cmdDetails = CommandState().obs;
  var allBuyerDeliveryModeList = [].obs;
  var allBuyerPaymentModeList = [].obs;
  var allcompletedCommands = [].obs;
  var allCommandsInProgress = [].obs;
  var date = DateTime.now().obs;
  var payementId = 1.obs;
  var deliveryId = 1.obs;
  var total = 0.0.obs;
  @override
  void onInit() {
    super.onInit();
    getDeliveryModeId();
    getPayementModeId();
  }

  CommandController() {
    cmdRepository = CmdRepository();
  }
  CmdRepository? cmdRepository;

  List<String> processParts = ["Delivery".tr, "Payment".tr, "Summary".tr];

  getBuyerConfirmedCommands() async {
    try {
      isLoading(true);
      List<Command> fechedCommandList =
          await cmdRepository!.getBuyerCommands("confirmed");
      allcompletedCommands.value = fechedCommandList;
    } finally {
      isLoading(false);
    }
  }

  getBuyerNonConfirmedCommands() async {
    try {
      isLoading(true);
      List<Command> fechedCommandList =
          await cmdRepository!.getBuyerCommands("not_confirmed");
      allcompletedCommands.value = fechedCommandList;
    } finally {
      isLoading(false);
    }
  }

  getBuyerPendignCommands() async {
    try {
      isLoading(true);
      List<Command> fechedCommandList =
          await cmdRepository!.getBuyerCommands("pending");
      print(fechedCommandList.length);
      allCommandsInProgress.value = fechedCommandList;
    } finally {
      isLoading(false);
    }
  }

  getBuyerHistoryCommands() async {
    try {
      isLoading(true);

      List<Command> fechedCommandList =
          await cmdRepository!.getBuyerCommands("all");
      allBuyerCommandsHistory.value = fechedCommandList;
    } finally {
      isLoading(false);
    }
  }

  getBuyerCommandState(commandId) async {
    try {
      isLoading(true);

      CommandState fechedCommandList =
          await cmdRepository!.getBuyerCommandsState(commandId);
      cmdDetails.value = fechedCommandList;
    } finally {
      isLoading(false);
    }
  }

  passCommand() async {
    isLoading(true);

    try {
      final fetchedStatusCode = await cmdRepository!.passCommand(
        payementId.value,
        deliveryId.value,
        date.value.toString(),
      );
      if (fetchedStatusCode == 200) {
        final snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Your order done with success'.tr,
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
        currentProcessIndex.value = 0;
        deliveryId.value = 1;
        payementId.value = 1;
        Get.find<CartController>().qte.value = 1;
        Get.find<CartController>().cartProducts.value = [];
        Get.find<CartController>().getCartProducts();
        Get.back();
      }
    } finally {
      isLoading(false);
    }
  }

  passDirectCommand(product, qte) async {
    isLoading(true);

    try {
      final fetchedStatusCode = await cmdRepository!.passDirectCommand(
        payementId.value,
        deliveryId.value,
        date.value.toString(),
        product,
        qte,
      );
      if (fetchedStatusCode == 200) {
        final snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            'Your order done with success'.tr,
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
        currentProcessIndex.value = 0;
        cartController.qte.value = 1;
        deliveryId.value = 1;
        payementId.value = 1;
        // Get.find<CartController>().getCartProducts(1);
        Get.back();
      }
    } finally {
      isLoading(false);
    }
  }

  getDeliveryModeId() async {
    try {
      isLoading(true);

      List<Delivery> fechedCommandList =
          await cmdRepository!.getBuyerDeliveryMode();
      allBuyerDeliveryModeList.value = fechedCommandList;
    } finally {
      isLoading(false);
    }
  }

  getPayementModeId() async {
    try {
      isLoading(true);

      List<Payement> fechedCommandList =
          await cmdRepository!.getBuyerPaymentMode();
      allBuyerPaymentModeList.value = fechedCommandList;
    } finally {
      isLoading(false);
    }
  }

  double? calculateTotal(List<CartProduct> listProduct) {
    total.value = 0;
    List<double> numbers = [];
    double sum = 0.0;

    listProduct.forEach((element) {
      numbers.add(double.parse(element.price!) *
          int.parse(element.quantity!.value.toString()));
    });
    for (double number in numbers) {
      sum += number;

      if (deliveryId == 2) {
        total.value = sum + 0;
      } else {
        total.value = sum;
      }
    }
  }
}
