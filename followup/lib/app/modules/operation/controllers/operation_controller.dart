import 'package:followup/app/data/models/colie_data.dart';
import 'package:followup/app/data/models/colierInfo_model.dart';
import 'package:followup/app/data/models/stockInfo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:followup/Values/AppTheme.dart';
import 'package:followup/Values/Dimens.dart';
import 'package:followup/app/data/models/destinataire_model.dart';
import 'package:followup/app/data/models/inOperation.dart';
import 'package:followup/app/data/models/nonValider.dart';
import 'package:followup/app/modules/auth/widgets/custom_auth_input.dart';
import 'package:followup/app/modules/home/controllers/home_controller.dart';
import 'package:followup/app/modules/operation/providers/operation_provider.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/app/services/auth_service.dart';
import 'package:followup/utils/size.dart';
import 'package:followup/widgets/reusableButton.dart';

import '../../../../widgets/spaces.dart';

class OperationController extends GetxController {
  int? selectedRaison;
  final raisonKey = GlobalKey<FormState>().obs;

  var controllerRaison = TextEditingController();
  var controllerQteReturned = TextEditingController();
  var controllerQteleaved = TextEditingController();
  var controllerQteLevreson = TextEditingController();
  var controllerQteReele = TextEditingController();
  OperationProvider? operationProvider;
  HomeController homeController = Get.put(HomeController());
  var userinLocal = Get.put(AuthService());

  List<ListItem> NonValiditems = [
    ListItem(title: 'Qté.U de bon de livraison différente qté réelle'),
    ListItem(title: 'Erreurs de fournisseurs'),
    ListItem(title: 'Autre'),
    // Add more items as needed
  ];
  var destinationValue = Destinataire().obs;

  List<ListItem> Enteritems = [
    ListItem(title: 'Qté de bon de livraison'),
    ListItem(title: 'Qté de bon de Réelle'),
    // Add more items as needed
  ];

  var colisInformation = [
    "Désignation : roulement10 mm",
    "Fournisseur : Outisstar",
    "Quantité Unitaire : 10",
  ];

  var destinataireList = <Destinataire>[].obs;
  var stockInfoList = <StockInfo>[].obs;
  var coliesDataList = <ColieData>[].obs;
  // var coliesOutList = <>[].obs;
  var isLoading = false.obs;
  var sortAsc = true.obs;

  OperationController() {
    operationProvider = Get.put(OperationProvider());
  }

  @override
  void onInit() {
    getStockInfo();
    getAllColieData();
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    controllerRaison.clear();
    controllerQteReturned.clear();
    controllerQteleaved.clear();
    controllerQteLevreson.clear();
    controllerQteReele.clear();
    super.onClose();
  }

  showDialogConfirm() {
    showDialog(
        barrierDismissible: true,
        context: Get.context!,
        builder: (context) {
          return Container(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: Dimens.space_8px,
                  right: Dimens.space_8px,
                ),
                child: Card(
                  elevation: 0,
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Padding(
                        padding: EdgeInsets.all(Dimens.space_20px),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Center(
                              child: Text(
                                "Confirmation",
                                style: TextStyle(color: Color.fromARGB(255, 112, 111, 111), fontFamily: AppTheme.fontPoppinsMedium, fontSize: Dimens.text_size_mediumx),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: Dimens.space_16px,
                            right: Dimens.space_20px,
                            left: Dimens.space_20px,
                          ),
                          child: Text(
                            "Sélectionner le type de mouvement",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black, fontFamily: AppTheme.fontPoppinsMedium, fontSize: Dimens.text_size_mediumx),
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(Dimens.space_10px),
                            child: SizedBox(
                              height: Dimens.size_bubble,
                              child: ElevatedButton(
                                onPressed: () {
                                  Get.back();
                                  showEnterValidationDialog();
                                },
                                style: ButtonStyle(
                                  elevation: MaterialStateProperty.all<double>(0),
                                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimens.space_6px)),
                                  ),
                                  padding: MaterialStateProperty.all<EdgeInsets>(const EdgeInsets.all(0)),
                                ),
                                child: Ink(
                                  decoration: BoxDecoration(color: const Color.fromARGB(255, 25, 150, 29), borderRadius: BorderRadius.circular(Dimens.space_6px)),
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: const Text(
                                      "In",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: Dimens.text_size_xmedium, color: Colors.white, fontFamily: AppTheme.fontPoppinsMedium),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(Dimens.space_10px),
                            child: SizedBox(
                              height: Dimens.size_bubble,
                              child: ElevatedButton(
                                onPressed: () async {
                                  Get.toNamed(Routes.SortieScreen);
                                  getAllDestinataires();
                                },
                                style: ButtonStyle(
                                  elevation: MaterialStateProperty.all<double>(0),
                                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimens.space_6px)),
                                  ),
                                  padding: MaterialStateProperty.all<EdgeInsets>(const EdgeInsets.all(0)),
                                ),
                                child: Ink(
                                  decoration: BoxDecoration(color: const Color.fromARGB(255, 189, 16, 4), borderRadius: BorderRadius.circular(Dimens.space_6px)),
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: const Text(
                                      "Out",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: Dimens.text_size_xmedium, color: Colors.white, fontFamily: AppTheme.fontPoppinsMedium),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(Dimens.space_10px),
                            child: SizedBox(
                              height: Dimens.size_bubble,
                              child: ElevatedButton(
                                onPressed: () async {
                                  Get.toNamed(Routes.ReturnScreen);
                                  getAllDestinataires();
                                },
                                style: ButtonStyle(
                                  elevation: MaterialStateProperty.all<double>(0),
                                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimens.space_6px)),
                                  ),
                                  padding: MaterialStateProperty.all<EdgeInsets>(const EdgeInsets.all(0)),
                                ),
                                child: Ink(
                                  decoration: BoxDecoration(color: const Color.fromARGB(255, 4, 66, 116), borderRadius: BorderRadius.circular(Dimens.space_6px)),
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: const Text(
                                      "Retour",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: Dimens.text_size_xmedium, color: Colors.white, fontFamily: AppTheme.fontPoppinsMedium),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }

  showNonConfirmDialog() {
    showDialog(
        barrierDismissible: true,
        context: Get.context!,
        builder: (context) {
          return Form(
            key: raisonKey.value,
            child: Container(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: Dimens.space_8px,
                    right: Dimens.space_8px,
                  ),
                  child: Card(
                    elevation: 0,
                    color: Colors.white,
                    child: Container(
                      margin: const EdgeInsets.all(15),
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.all(Dimens.space_20px),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const <Widget>[
                                Center(
                                  child: Text(
                                    "Raison",
                                    style: TextStyle(color: Colors.black, fontFamily: AppTheme.fontPoppinsMedium, fontSize: Dimens.text_size_mediumx),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StatefulBuilder(builder: (context, setState) {
                            return Column(children: [
                              for (var i = 0; i < 3; i++)
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedRaison = i;
                                    });

                                    // Update the UI
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 20),
                                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
                                    decoration: BoxDecoration(
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color.fromARGB(255, 206, 201, 201),
                                          spreadRadius: 4,
                                          blurRadius: 7,
                                          offset: Offset(1, 1),
                                        )
                                      ],
                                      color: selectedRaison != i ? const Color.fromARGB(235, 255, 255, 255) : Colors.blue,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        topRight: Radius.circular(20),
                                        bottomRight: Radius.circular(20),
                                        bottomLeft: Radius.circular(20),
                                      ),
                                    ),
                                    child: Text(
                                      '${NonValiditems[i].title}'.tr,
                                      style: TextStyle(
                                        color: selectedRaison != i ? Theme.of(context).iconTheme.color : const Color.fromARGB(235, 255, 255, 255),
                                        fontWeight: FontWeight.w700,
                                        fontFamily: AppTheme.fontPoppinsMedium,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              Visibility(
                                visible: selectedRaison == 2,
                                child: CustomAuthInput(
                                  textEditingController: controllerRaison,
                                  label: "Pourquoi ?".tr,
                                  labelColor: Colors.white,
                                  validator: (input) => (input!.isEmpty) ? "Devrait être une raison valable".tr : null,
                                ),
                              ),
                              kSpaceVert20,
                              Container(
                                width: 300,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: ReusableButton(
                                          title: 'Submit'.tr,
                                          color: Colors.green,
                                          onPress: () {
                                            DateFormat formatter = DateFormat('yyyy-MM-dd');

                                            String formattedDate = formatter.format(DateTime.now());
                                            if (selectedRaison == 2) {
                                              if (raisonKey.value.currentState!.validate()) {
                                                nonValiderOperation(NonValiderOperation(
                                                    userId: userinLocal.user.value.user!.id!,
                                                    referenceColie: homeController.colierInfo.value.reference.toString(),
                                                    idFournisseur: homeController.colierInfo.value.idFournisseur!,
                                                    raison: controllerRaison.text,
                                                    quantiteAvantTraitement: homeController.colierInfo.value.qteUnitaire!,
                                                    quantiteApresTraitement: homeController.colierInfo.value.qteUnitaire!,
                                                    dateDeScan: formattedDate));
                                              }
                                            } else {
                                              nonValiderOperation(NonValiderOperation(
                                                  userId: userinLocal.user.value.user!.id!,
                                                  referenceColie: homeController.colierInfo.value.reference!.toString(),
                                                  idFournisseur: homeController.colierInfo.value.idFournisseur!,
                                                  raison: NonValiditems[selectedRaison!].title,
                                                  quantiteAvantTraitement: homeController.colierInfo.value.qteUnitaire!,
                                                  quantiteApresTraitement: homeController.colierInfo.value.qteUnitaire!,
                                                  dateDeScan: formattedDate));
                                            }
                                          }),
                                    ),
                                  ],
                                ),
                              ),
                            ]);
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        });
  }

  showEnterValidationDialog() {
    showDialog(
        barrierDismissible: true,
        context: Get.context!,
        builder: (context) {
          return Form(
            key: raisonKey.value,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(
                  left: Dimens.space_8px,
                  right: Dimens.space_8px,
                ),
                child: Card(
                  elevation: 0,
                  color: Colors.white,
                  child: Container(
                    margin: const EdgeInsets.all(15),
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Padding(
                          padding: const EdgeInsets.all(Dimens.space_20px),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const <Widget>[
                              Center(
                                child: Text(
                                  "Raison",
                                  style: TextStyle(color: Colors.black, fontFamily: AppTheme.fontPoppinsMedium, fontSize: Dimens.text_size_mediumx),
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatefulBuilder(
                          builder: (context, setState) {
                            return Column(
                              children: [
                                // for (var i = 0; i < 2; i++)
                                Container(
                                  width: width,
                                  child: Text(
                                    Enteritems[0].title.tr,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontPoppinsMedium,
                                      fontSize: 15.0,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                kSpaceHor10,
                                GestureDetector(
                                  // onTap: () {
                                  //   setState(() {
                                  //     selectedRaison = i;
                                  //   });

                                  //   // Update the UI
                                  // },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(vertical: 20),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    decoration: const BoxDecoration(
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color.fromARGB(255, 206, 201, 201),
                                          spreadRadius: 4,
                                          blurRadius: 7,
                                          offset: Offset(1, 1),
                                        )
                                      ],
                                      color: Color.fromARGB(235, 255, 255, 255),
                                      borderRadius: BorderRadius.only(
                                        topLeft: Radius.circular(20),
                                        topRight: Radius.circular(20),
                                        bottomRight: Radius.circular(20),
                                        bottomLeft: Radius.circular(20),
                                      ),
                                    ),
                                    child: TextFormField(
                                      validator: (value) => value!.isEmpty ? "fill the input is required" : null,
                                      controller: controllerQteLevreson,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      decoration: const InputDecoration(
                                        hintText: "Qté de bon de livraison",
                                        hintStyle: TextStyle(
                                          color: Colors.grey,
                                          fontSize: Dimens.text_size_xsmal,
                                          fontFamily: AppTheme.fontPoppinsMedium,
                                        ),
                                        filled: true,
                                        fillColor: Colors.transparent,
                                        labelStyle: TextStyle(fontSize: Dimens.text_size_small, fontWeight: FontWeight.w400, fontFamily: AppTheme.fontPoppinsMedium),
                                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: Colors.transparent)),
                                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide.none),
                                        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: Colors.transparent)),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide.none),
                                        contentPadding: EdgeInsets.all(Dimens.space_8px),
                                      ),
                                      style: TextStyle(
                                        color: Theme.of(context).iconTheme.color,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: AppTheme.fontPoppinsMedium,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),

                                Container(
                                  width: width,
                                  child: Text(
                                    "${Enteritems[1].title}".tr,
                                    style: const TextStyle(fontFamily: AppTheme.fontPoppinsMedium, fontSize: 15.0, color: Colors.grey, fontWeight: FontWeight.w500),
                                  ),
                                ),
                                kSpaceHor10,
                                GestureDetector(
                                  // onTap: () {
                                  //   setState(() {
                                  //     selectedRaison = i;
                                  //   });

                                  //   // Update the UI
                                  // },
                                  child: Container(
                                      margin: const EdgeInsets.symmetric(vertical: 20),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      decoration: const BoxDecoration(
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color.fromARGB(255, 206, 201, 201),
                                            spreadRadius: 4,
                                            blurRadius: 7,
                                            offset: Offset(1, 1),
                                          )
                                        ],
                                        color: Color.fromARGB(235, 255, 255, 255),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          topRight: Radius.circular(20),
                                          bottomRight: Radius.circular(20),
                                          bottomLeft: Radius.circular(20),
                                        ),
                                      ),
                                      child: TextFormField(
                                        validator: (value) => value!.isEmpty ? "fill the input is required" : null,
                                        controller: controllerQteReele,
                                        keyboardType: TextInputType.number,
                                        textAlign: TextAlign.center,
                                        decoration: const InputDecoration(
                                          hintText: "Qté de bon de Réelle",
                                          hintStyle: TextStyle(
                                            color: Colors.grey,
                                            fontSize: Dimens.text_size_xsmal,
                                            fontFamily: AppTheme.fontPoppinsMedium,
                                          ),
                                          filled: true,
                                          fillColor: Colors.transparent,
                                          labelStyle: TextStyle(fontSize: Dimens.text_size_small, fontWeight: FontWeight.w400, fontFamily: AppTheme.fontPoppinsMedium),
                                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: Colors.transparent)),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide.none),
                                          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide(color: Colors.transparent)),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide.none),
                                          contentPadding: EdgeInsets.all(Dimens.space_8px),
                                        ),
                                        style: TextStyle(
                                          color: Theme.of(context).iconTheme.color,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: AppTheme.fontPoppinsMedium,
                                          fontSize: 15,
                                        ),
                                      )),
                                ),

                                kSpaceVert20,
                                Container(
                                  width: 300,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: ReusableButton(
                                          title: 'Submit'.tr,
                                          color: Colors.green,
                                          onPress: () {
                                            if (raisonKey.value.currentState?.validate() ?? false) {
                                              DateFormat formatter = DateFormat('yyyy-MM-dd');
                                              String formattedDate = formatter.format(DateTime.now());
                                              final inOperation = InOperation(
                                                userId: userinLocal.user.value.user!.id!,
                                                referenceColie: homeController.colierInfo.value.reference.toString(),
                                                idFournisseur: homeController.colierInfo.value.idFournisseur!,
                                                quantiteAvantTraitement: controllerQteLevreson.text.isEmpty ? 0 : int.parse(controllerQteLevreson.text),
                                                quantiteApresTraitement: controllerQteReele.text.isEmpty ? 0 : int.parse(controllerQteReele.text),
                                                dateDeScan: formattedDate,
                                              );
                                              saveInOperation(inOperation);
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        });
  }

  getAllDestinataires() async {
    try {
      isLoading(true);

      destinataireList.value = await operationProvider!.getAllDestinataires();
    } finally {
      isLoading(false);
    }
  }

  getStockInfo() async {
    try {
      isLoading(true);
      stockInfoList.value = await operationProvider!.getStockInfo();
    } finally {
      isLoading(false);
    }
  }

  void sortDataList() {
    coliesDataList.sort((a, b) {
      if (!sortAsc.value) {
        return a.createdAt!.compareTo(b.createdAt!);
      } else {
        return b.createdAt!.compareTo(a.createdAt!);
      }
    });
    sortAsc.value = !sortAsc.value;
  }

  saveInOperation(body) async {
    try {
      isLoading(true);

      final fetchedStatusCode = await operationProvider!.saveInOperation(body);

      if (fetchedStatusCode == 200) {
        // homeController.cameraController!.stop();
        // homeController.cameraController!.start();

        if (int.parse(controllerQteReele.text) != int.parse(controllerQteLevreson.text)) {
          // controllerQteReele.clear();
          // controllerQteLevreson.clear();
          Get.back();
          Get.back();
          Get.snackbar(
            "Error", // Title text
            "Il y a une erreur au niveau du stock. Un e-mail a été envoyé au responsable du dépôt", // Message text
            snackPosition: SnackPosition.BOTTOM, // Position of the snackbar
            backgroundColor: Colors.red, // Background color
            colorText: Colors.white, // Text color
          );
          //
        } else {
          Get.back();
          Get.back();
          final snackBar = SnackBar(
            backgroundColor: Colors.green,
            content: const Text('Commande entrez avec succès'),
            action: SnackBarAction(
              label: 'ok',
              onPressed: () {
                controllerQteReele.clear();
                controllerQteLevreson.clear();
                Get.focusScope?.unfocus();
                // Some code to undo the change.
              },
            ),
          );
          ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        }

        // Find the ScaffoldMessenger in the widget tree
        // and use it to show a SnackBar.
      }
    } catch (e) {
      final snackBar = SnackBar(
        backgroundColor: const Color.fromARGB(255, 207, 28, 5),
        content: Text(
          e.toString(),
          style: const TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          label: 'ok',
          onPressed: () {
            controllerQteReele.clear();
            controllerQteLevreson.clear();
            Get.focusScope?.unfocus();

            // Some code to undo the change.
          },
        ),
      );

      // Find the ScaffoldMessenger in the widget tree
      // and use it to show a SnackBar.
      ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
      Get.back();
      Get.back();
    } finally {
      controllerQteReele.clear();
      controllerQteLevreson.clear();
      isLoading(false);
    }
  }

  saveOutOperation(body) async {
    ColierInfo colierInfo = Get.find<HomeController>().colierInfo.value;

    final quantityInStock = colierInfo.quantiteDisponible ?? 0;
    final enteredQuantity = body.quantiteSortie;

    if (enteredQuantity > quantityInStock) {
      Get.focusScope?.unfocus();
      final snackBar = SnackBar(
        backgroundColor: const Color.fromARGB(255, 207, 28, 5),
        content: const Text(
          "La quantité saisie dépasse la disponibilité en stock.",
          style: TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          label: 'ok',
          onPressed: () {
            controllerQteReele.clear();
            controllerQteLevreson.clear();
            Get.focusScope?.unfocus();

            // Some code to undo the change.
          },
        ),
      );
      ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
    } else {
      try {
        isLoading(true);
        var fetchedStatusCode = await operationProvider!.saveOutOperation(body);

        if (fetchedStatusCode == 200) {
          controllerQteleaved.clear();
          Get.back();
          Get.back();

          final snackBar = SnackBar(
            backgroundColor: Colors.green,
            content: const Text('Commande sortie avec succès'),
            action: SnackBarAction(
              label: 'ok',
              onPressed: () {
                controllerQteReele.clear();
                controllerQteLevreson.clear();
                Get.focusScope?.unfocus();

                // Some code to undo the change.
              },
            ),
          );

          // Find the ScaffoldMessenger in the widget tree
          // and use it to show a SnackBar.
          ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
          Get.back();
          Get.back();
        }
      } catch (e) {
        final snackBar = SnackBar(
          backgroundColor: const Color.fromARGB(255, 207, 28, 5),
          content: Text(
            e.toString(),
            style: const TextStyle(color: Colors.white),
          ),
          action: SnackBarAction(
            label: 'ok',
            onPressed: () {
              controllerQteReele.clear();
              controllerQteLevreson.clear();
              Get.focusScope?.unfocus();

              // Some code to undo the change.
            },
          ),
        );

        // Find the ScaffoldMessenger in the widget tree
        // and use it to show a SnackBar.
        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        Get.offNamedUntil(Routes.HOME, (route) => true);
      } finally {
        isLoading(false);
      }
    }
  }

  saveRoteurOperation(body) async {
    try {
      isLoading(true);

      var fetchedStatusCode = await operationProvider!.saveRoteurOperation(body);

      if (fetchedStatusCode == 200) {
        controllerQteReturned.clear();

        Get.back();
        Get.back();

        final snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: const Text('Commande retournez avec succès'),
          action: SnackBarAction(
            label: 'ok',
            onPressed: () {
              controllerQteReele.clear();
              controllerQteLevreson.clear();
              Get.focusScope?.unfocus();

              // Some code to undo the change.
            },
          ),
        );

        // Find the ScaffoldMessenger in the widget tree
        // and use it to show a SnackBar.
        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
        Get.back();
      }
    } catch (e) {
      final snackBar = SnackBar(
        backgroundColor: const Color.fromARGB(255, 207, 28, 5),
        content: Text(
          e.toString(),
          style: const TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          label: 'ok',
          onPressed: () {
            controllerQteReele.clear();
            controllerQteLevreson.clear();
            Get.focusScope?.unfocus();

            // Some code to undo the change.
          },
        ),
      );

      // Find the ScaffoldMessenger in the widget tree
      // and use it to show a SnackBar.
      ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
      Get.back();
      Get.back();
    } finally {
      isLoading(false);
    }
  }

  nonValiderOperation(NonValiderOperation body) async {
    try {
      isLoading(true);

      final fetchedStatusCode = await operationProvider!.nonValiderOperation(body);

      if (fetchedStatusCode == 200) {
        Get.back();
        Get.back();
        final snackBar = SnackBar(
          backgroundColor: Colors.green,
          content: const Text('Commande Non Valider'),
          action: SnackBarAction(
            label: 'ok',
            onPressed: () {
              controllerQteReele.clear();
              controllerQteLevreson.clear();
              Get.focusScope?.unfocus();

              // Some code to undo the change.
            },
          ),
        );

        // Find the ScaffoldMessenger in the widget tree
        // and use it to show a SnackBar.
        ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
      }
    } catch (e) {
      final snackBar = SnackBar(
        backgroundColor: const Color.fromARGB(255, 207, 28, 5),
        content: Text(
          e.toString(),
          style: const TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          label: 'ok',
          onPressed: () {
            controllerQteReele.clear();
            controllerQteLevreson.clear();
            Get.focusScope?.unfocus();

            // Some code to undo the change.
          },
        ),
      );

      // Find the ScaffoldMessenger in the widget tree
      // and use it to show a SnackBar.
      ScaffoldMessenger.of(Get.context!).showSnackBar(snackBar);
      Get.back();
      Get.back();
    } finally {
      isLoading(false);
    }
  }

  //?-----------------------------------------------------------------------------
  //?-----------------------------------------------------------------------------

  Future<void> getAllColieData() async {
    try {
      try {
        isLoading(true);
        List<ColieData> data = await operationProvider!.getColiesData();
        coliesDataList.value = data;
        // Get.log("Data set");
        // Get.log(data.toString());
        // print(coliesDataList);
        // Get.log("Data se end");
      } finally {
        isLoading(false);
      }
    } catch (e) {
      printError(info: e.toString());
    }
  }
}

class ListItem {
  final String title;
  bool isSelected;

  ListItem({required this.title, this.isSelected = false});
}
