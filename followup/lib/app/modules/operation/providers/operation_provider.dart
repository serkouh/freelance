import 'dart:convert';

import 'package:followup/app/data/models/colie_data.dart';
import 'package:followup/app/data/models/stockInfo.dart';
import 'package:dio/dio.dart' as dioPack;
import 'package:followup/app/data/models/user_model.dart';
import 'package:followup/app/modules/home/controllers/home_controller.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:followup/app/Constants/constants.dart';
import 'package:followup/app/data/models/colierInfo_model.dart';
import 'package:followup/app/data/models/destinataire_model.dart';
import 'package:followup/app/data/models/inOperation.dart';
import 'package:followup/app/data/models/nonValider.dart';
import 'package:followup/app/data/models/outOperation.dart';
import 'package:followup/app/data/models/retourOperation.dart';
import 'package:followup/app/modules/auth/providers/dio_client.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/app/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OperationProvider extends GetConnect {
  DioClient? _httpClient;
  var userinLocal = Get.find<AuthService>().user;
  dioPack.Options? _optionsNetwork;
  dioPack.Options? _optionsCache;
  var baseUrl;
  late GetStorage _box;

  OperationProvider() {
    _box = GetStorage();

    baseUrl = Constants.baseUrlFinal;
    _httpClient = DioClient(baseUrl.toString(), dioPack.Dio());
  }
  final dio = dioPack.Dio();

  Future<OperationProvider> init() async {
    _optionsNetwork = _httpClient?.optionsNetwork;
    _optionsCache = _httpClient?.optionsCache;
    return this;
  }

  Future<List<StockInfo>> getStockInfo() async {
    final authService = Get.find<AuthService>();
    String? token = authService.user.value.token;
    if (token == null) {
      // reached in case of direct login without Register
      final userSavedData = _box.read("current_user");
      authService.user.value = User.fromJson(userSavedData);
      token = authService.user.value.toString();
    }
    final headers = {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };

    Get.log("-------------------------------------------------------");
    Get.log(headers.toString());
    Get.log("-------------------------------------------------------");

    dioPack.Response response;
    response = await _httpClient!.get(
      Constants.baseUrlFinal + Constants.get_stock_info,
      options: dioPack.Options(headers: headers),
    );

    if (response.statusCode == 200) {
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
      Get.log(response.statusCode.toString());
      if (response.statusCode == 200) {
        var map = response.data;

        List<StockInfo> destinataireList = [];
        map.forEach((element) {
          destinataireList.add(StockInfo.fromJson(element));
        });

        return destinataireList;
      }
    }

    throw Exception('Failed to fetch categories');
  }

  Future<List<Destinataire>> getAllDestinataires() async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
      Constants.baseUrlFinal + Constants.destinataire,
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
    );

    if (response.statusCode == 200) {
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
      Get.log(response.statusCode.toString());
      if (response.statusCode == 200) {
        var map = response.data;

        List<Destinataire> destinataireList = [];
        map.forEach((element) {
          destinataireList.add(Destinataire.fromJson(element));
        });
        return destinataireList;
      }
    }

    throw Exception('Failed to fetch categories');
  }

  Future<int?> saveInOperation(InOperation body) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    final query = {
      "reference_colie": body.referenceColie,
      "user_id": body.userId,
      "id_fournisseur": body.idFournisseur,
      "date_de_scan": body.dateDeScan,
      "Quantite_avant_traitement": body.quantiteAvantTraitement,
      "Quantite_apres_traitement": body.quantiteApresTraitement
    };
    response = await _httpClient!.post(
      Constants.baseUrlFinal + Constants.saveInOperation,
      options: dioPack.Options(
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
      data: query,
    );

    // if (response.statusCode == 200) {
    //   // Map<String, dynamic> map = json.decode(response.data);
    //   // user = User.fromJson(map);
    //   Get.offNamedUntil(Routes.HOME, (route) => false);
    // }

    return response.statusCode;
  }

  Future<int?> saveOutOperation(OutOperation body) async {
    String? token = Get.find<AuthService>().user.value.token;

    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    dioPack.Response response;
    // final query = {
    //   "reference_colie": body.referenceColie.toString(),
    //   "user_id": body.userId,
    //   "id_fournisseur": body.idFournisseur,
    //   "id_destinataire": body.idDestinataire,
    //   "date_de_scan": body.dateDeScan,
    //   "quantite_sortie": body.quantiteSortie
    // };
    final data = jsonEncode({
      "reference_colie": body.referenceColie.toString(),
      "user_id": body.userId,
      "id_fournisseur": body.idFournisseur,
      "id_destinataire": body.idDestinataire,
      "date_de_scan": body.dateDeScan,
      "quantite_sortie": body.quantiteSortie.toString()
    });

    response = await _httpClient!.post(
      Constants.baseUrlFinal + Constants.saveOutOperation,
      options: dioPack.Options(headers: headers),
      data: data,
    );

    if (response.statusCode == 200) {
      // Map<String, dynamic> map = json.decode(response.data);
      // user = User.fromJson(map);
      print("data $data");

      Get.offNamedUntil(Routes.HOME, (route) => true);
    }
    return response.statusCode;
  }

  Future<int?> saveRoteurOperation(RetourOperation body) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    final query = {
      "reference_colie": body.referenceColie,
      "user_id": body.userId,
      "id_fournisseur": body.idFournisseur,
      "id_destinataire": body.idDestinataire,
      "date_de_scan": body.dateDeScan,
      "quantite_retour": body.quantiteRetour.toString()
    };
    response = await _httpClient!.post(Constants.baseUrlFinal + Constants.saveRetourOperation,
        options: dioPack.Options(headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        }),
        data: query);

    return response.statusCode;
  }

  Future<int?> nonValiderOperation(NonValiderOperation body) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    final query = {
      "reference_colie": body.referenceColie,
      "user_id": body.userId,
      "id_fournisseur": body.idFournisseur,
      "date_de_scan": body.dateDeScan,
      // "statut": "Non_Valider",
      "raison": body.raison,
      "Quantite_avant_traitement": body.quantiteAvantTraitement,
      "Quantite_apres_traitement": body.quantiteApresTraitement
    };
    response = await _httpClient!.post(Constants.baseUrlFinal + Constants.nonValider,
        options: dioPack.Options(headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        }),
        data: query);

    return response.statusCode;
  }

  Future<ColierInfo> getColiesInfo(ref) async {
    String? token = Get.find<AuthService>().user.value.token;

    dioPack.Response response;
    response = await _httpClient!.get(
      Constants.baseUrlFinal + Constants.colies + "/$ref",
      options: dioPack.Options(headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }),
    );
    if (response.statusCode == 200) {
      List map = response.data;
      List<ColierInfo> colierInfoList = [];

      // user = User.fromJson(map);

      print("------------------------------");
      print(map.isEmpty);
      print(map);
      print("------------------------------");

      if (map.isNotEmpty) {
        var colis = ColierInfo.fromJson(map[0]);
        // for (ColierInfo element in map) {
        //   colierInfoList.add();
        //   return colierInfoList[0];
        // }

        return colis;
      }

      // colierInfoList = map;
    }

    throw Exception('Failed to fetch colierInfo');
  }

  Future<List<ColieData>> getColiesData() async {
    try {
      final authService = Get.find<AuthService>();
      String? token = authService.user.value.token;
      if (token == null) {
        // reached in case of direct login without Register
        final userSavedData = _box.read("current_user");
        authService.user.value = User.fromJson(userSavedData);
        token = authService.user.value.toString();
      }
      final headers = {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      };

      dioPack.Response response;
      response = await _httpClient!.get(
        Constants.baseUrlFinal + Constants.all_operations,
        options: dioPack.Options(headers: headers),
      );

      if (response.statusCode == 200) {
        // // Map<String, dynamic> map = json.decode(response.data);
        // // user = User.fromJson(map);
        // Get.log(response.statusCode.toString());
        // if (response.statusCode == 200) {
        //   Get.log(response.data.toString());
        //   final List<ColieData> coliesList = (response.data as List<Map<String, dynamic>>).map((Map<String, dynamic> e) => ColieData.fromJson(e)).toList();
        //   return coliesList;
        // }
        var map = response.data;

        List<ColieData> coliesList = [];
        map.forEach((element) {
          coliesList.add(ColieData.fromJson(element));
        });
        print("Hello");
        print(coliesList);
        return coliesList;
      }

      throw Exception('Failed to fetch colies in');
    } catch (e) {
      print(e);
      Get.log(e.toString());
      return [];
    }
  }
}
