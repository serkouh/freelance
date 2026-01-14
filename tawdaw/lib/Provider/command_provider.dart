// ignore_for_file: file_names, avoid_print

import 'package:dio/dio.dart' as dioPack;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../Constants/constants.dart';
import '../models/Command.dart';
import '../models/Products.dart' as product;
import '../models/commandState.dart';
import '../models/delivery.dart';
import '../models/payment.dart';
import '../services/auth_service.dart';
import 'dio_client.dart';

class CmdApiProvider extends GetxService {
  DioClient? _httpClient;

  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
  late GetStorage _box;

  CmdApiProvider() {
    _box = new GetStorage();

    baseUrl = Constants.baseUrl;
    _httpClient = DioClient(this.baseUrl, dioPack.Dio());
  }
  final dio = dioPack.Dio();

  Future<CmdApiProvider> init() async {
    _optionsNetwork = _httpClient?.optionsNetwork;
    _optionsCache = _httpClient?.optionsCache;
    return this;
  }

  Future<int?> passCommand(
    int payementId,
    int deliveryId,
    String date,
  ) async {
    dioPack.Response response;
    var userId = Get.find<AuthService>().user.value.userData!.id;
    var token = Get.find<AuthService>().user.value.token;

    response =
        await _httpClient!.post(Constants.baseUrlFinal + Constants.passCommand,
            options: dioPack.Options(headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            }),
            data: {
          "user_id": userId,
          "payment_mode_id": payementId,
          "delivery_mode_id": deliveryId,
          "date_cmd": date
        });

    if (response.statusCode == 402) {
      // Utils.updateConnectedUserPay(map["error"]["message"], check);
    } else if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        return map["code"];
      }
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
      // Utils.updateConnectedUserLogin(user, check);
    }
    throw Exception('Something wrong try again'.tr);
  }

 Future<int?> passDirectCommand(
    int payementId,
    int deliveryId,
    String date,
    product.Product product,
    int qte,
  ) async {
    dioPack.Response response;
    var userId = Get.find<AuthService>().user.value.userData!.id;
    var token = Get.find<AuthService>().user.value.token;

    response =
        await _httpClient!.post("${Constants.baseUrlFinal + Constants.passDirectCommand}/$userId${Constants.product}/${product.id}",
            options: dioPack.Options(headers: {
              "Content-Type": "application/json",
              "Authorization": "Bearer $token",
            }),
            data: {
          
          "payment_mode_id": payementId,
          "delivery_mode_id": deliveryId,
          "date_cmd": date,
          "qte": qte,
        });

    if (response.statusCode == 402) {
      // Utils.updateConnectedUserPay(map["error"]["message"], check);
    } else if (response.statusCode == 200) {
      var map = response.data;
      if (map["code"] == 200) {
        return map["code"];
      }
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
      // Utils.updateConnectedUserLogin(user, check);
    }
    throw Exception('Something wrong try again'.tr);
  }

  Future<List<Command>> getBuyerCommands(
    String commandType,
  ) async {
    dioPack.Response response;
    var token = Get.find<AuthService>().user.value.token;
    var userId = Get.find<AuthService>().user.value.userData!.id;

    response = await _httpClient!.get(
      "${Constants.baseUrlFinal}${Constants.Command}/$userId/$commandType",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      
    );

    if (response.statusCode == 402) {
      // Utils.updateConnectedUserPay(map["error"]["message"], check);
    } else if (response.statusCode == 200) {
      Map<String, dynamic> map = response.data;

      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
      List<Command> commandList = [];
      map["data"].forEach((element) {
        commandList.add(Command.fromJson(element));
      });
      return commandList;
      // Utils.updateConnectedUserLogin(user, check);
    }
    throw Exception('Something wrong try again'.tr);
  }
 Future<CommandState> getBuyerCommandsState(
    String commandId,
  ) async {
    dioPack.Response response;
    var token = Get.find<AuthService>().user.value.token;
    // var userId = Get.find<AuthService>().user.value.userData!.id;

    response = await _httpClient!.get(
      "${Constants.baseUrlFinal}${Constants.CommandState}/$commandId",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
      
    );

    if (response.statusCode == 402) {
      // Utils.updateConnectedUserPay(map["error"]["message"], check);
    } else if (response.statusCode == 200) {
      Map<String, dynamic> map = response.data;

      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
    var   commandList = CommandState.fromJson( map["command"]);
      // map["command"].forEach((element) {
      //   commandList.add(Command.fromJson(element));
      // });
      return commandList;
      // Utils.updateConnectedUserLogin(user, check);
    }
    throw Exception('Something wrong try again'.tr);
  }

  Future<List<Delivery>> getBuyerDeliveryMode() async {
    dioPack.Response response;
    var token = Get.find<AuthService>().user.value.token;
    var userId = Get.find<AuthService>().user.value.userData!.id;

    response = await _httpClient!.get(
      "${Constants.baseUrlFinal}${Constants.delivery_mode_id}",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
    );

    if (response.statusCode == 402) {
      // Utils.updateConnectedUserPay(map["error"]["message"], check);
    } else if (response.statusCode == 200) {
      Map<String, dynamic> map = response.data;

      if (map["code"] == 200) {
        List<Delivery> deliveryModeList = [];

        
        map["Delivery_modes"].forEach((element) {
          deliveryModeList.add(Delivery.fromJson(element));
        });
        return deliveryModeList;
      }
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);

      // Utils.updateConnectedUserLogin(user, check);
    }
    throw Exception('Something wrong try again'.tr);
  }

   Future<List<Payement>> getBuyerPaymentMode() async {
    dioPack.Response response;
    var token = Get.find<AuthService>().user.value.token;
    var userId = Get.find<AuthService>().user.value.userData!.id;

    response = await _httpClient!.get(
      "${Constants.baseUrlFinal}${Constants.payment_mode_id}",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
    );

    if (response.statusCode == 402) {
      // Utils.updateConnectedUserPay(map["error"]["message"], check);
    } else if (response.statusCode == 200) {
      Map<String, dynamic> map = response.data;

      if (map["code"] == 200) {
        List<Payement> payementModeList = [];

        
        map["Payment_modes"].forEach((element) {
          payementModeList.add(Payement.fromJson(element));
        });
        return payementModeList;
      }
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);

      // Utils.updateConnectedUserLogin(user, check);
    }
    throw Exception('Something wrong try again'.tr);
  }
}
