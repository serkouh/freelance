import 'package:get/get.dart';
import 'package:dio/dio.dart' as dioPack;

import '../Provider/command_provider.dart';
import '../models/Command.dart';
import '../models/Products.dart' as product;
import '../models/commandState.dart';
import '../models/delivery.dart';
import '../models/payment.dart';

class CmdRepository {
  late CmdApiProvider _cmdApiProvider;

  CmdRepository() {
    _cmdApiProvider = Get.put(CmdApiProvider());
  }

  Future<int?> passCommand(
    int payementId,
    int deliveryId,
    String date,
  ) {
    return _cmdApiProvider.passCommand(
      payementId,
      deliveryId,
      date,
    );
  }

  Future<int?> passDirectCommand(
    int payementId,
    int deliveryId,
    String date,
    product.Product product,
    int qte,
  ) {
    return _cmdApiProvider.passDirectCommand(
      payementId,
      deliveryId,
      date,
      product,
      qte,
    );
  }

  Future<List<Command>> getBuyerCommands( String commandType) {
    return _cmdApiProvider.getBuyerCommands(commandType, );
  }
 Future<CommandState> getBuyerCommandsState(
    String commandId,
  )  {
    return _cmdApiProvider.getBuyerCommandsState(commandId);
  }

  Future<List<Delivery>> getBuyerDeliveryMode() {
    return _cmdApiProvider.getBuyerDeliveryMode();
  }

  Future<List<Payement>> getBuyerPaymentMode() {
    return _cmdApiProvider.getBuyerPaymentMode();
  }
}
