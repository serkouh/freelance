import 'package:followup/app/modules/home/providers/statistics_provider.dart';
import 'package:followup/app/modules/home/views/home_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:followup/app/data/models/colierInfo_model.dart';
import 'package:followup/app/modules/operation/providers/operation_provider.dart';

import '../../../data/models/statistics.dart' as stats;
// import 'package:permission_handler/permission_handler.dart';

class HomeController extends GetxController {
  var isScanPageActive = false.obs;

  void toggleIsScanPageActive(bool? val) {
    isScanPageActive.value = val ?? !isScanPageActive.value;
    final isTorchOn = cameraController!.torchState.value == TorchState.on;
    if (isScanPageActive.value == false && isTorchOn) {
      cameraController?.toggleTorch();
    }
  }

  HomeController() {
    operationProvider = Get.put(OperationProvider());
  }

  final count = 0.obs;
  OperationProvider? operationProvider;
  var colierInfo = ColierInfo().obs;
  var statistics = stats.Statistics().obs;

  MobileScannerController? cameraController = MobileScannerController();

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onInit() {
    super.onInit();
    // requestCameraPermission();
    getAllStatistics();
    cameraController!.stop();
  }

  @override
  void onClose() {
    super.onClose();
  }

  List<Statistics> statisticList = [];
  var currentIndex = 0;
  // var list = [
  //   'Qté de bon de livraison différente qté real de colis',
  //   'Qté de bon de livraison différente qté base données',
  //   'Qté de base données différente qté real de colis'
  // ];

  var isLoading = false.obs;
  var images = <String>[].obs;
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  int? selectedRaison;

//  @override
//   void dispose() {
//     controller.dispose();
//     super.dispose();
//   }

  // Future<void> requestCameraPermission() async {
  //   final status = await Permission.camera.request();
  //   if (status.isGranted) {
  //     // Permission granted, continue with QR code scanning.
  //   } else {
  //     // Permission denied, handle accordingly (e.g., show an error message).
  //   }
  // }

  Future<void> getColiesInfo(ref) async {
    colierInfo.value = ColierInfo();
    try {
      isLoading(true);

      colierInfo.value = await operationProvider!.getColiesInfo(ref);
    } finally {
      isLoading(false);
    }
  }

  Future<void> getAllStatistics() async {
    statistics.value = stats.Statistics();
    try {
      isLoading(true);

      statistics.value = await StatisticsProvider().getAllStatistics();
      statisticList = [
        Statistics(name: "Total fournisseurs", count: statistics.value.getTotalFournisseur.toString()),
        Statistics(name: "Total Destinataire", count: statistics.value.getTotalDestinataire.toString()),
        Statistics(name: "Total Colie`", count: statistics.value.getTotalColie.toString()),
        Statistics(name: "Produits in", count: statistics.value.totalProduitIn.toString()),
        Statistics(name: "Produits out", count: statistics.value.totalProduitOut.toString()),
        Statistics(name: "Produits retour", count: statistics.value.totalProduitRetour.toString()),
        Statistics(name: "Total Operation", count: statistics.value.totalOperation.toString()),
        Statistics(name: "Total Operation Annulee", count: statistics.value.totalOperationAnnulee.toString()),
        Statistics(name: "Total Operation Corrigee", count: statistics.value.totalOperationCorrigee.toString()),
        Statistics(name: "Total Operation Derogee", count: statistics.value.totalOperationDerogee.toString()),
        Statistics(name: "Total Operation Pending", count: statistics.value.totalOperationPending.toString()),
        Statistics(name: "Total Operation In", count: statistics.value.operationIn.toString()),
        Statistics(name: "Total Operation Out", count: statistics.value.operationOut.toString()),
        Statistics(name: "Total Operation Return", count: statistics.value.operationReturn.toString()),
      ];
    } finally {
      isLoading(false);
    }
  }
}
