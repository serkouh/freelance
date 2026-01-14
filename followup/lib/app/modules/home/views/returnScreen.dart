import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:followup/Values/AppTheme.dart';
import 'package:followup/Values/Dimens.dart';
import 'package:followup/app/data/models/destinataire_model.dart';
import 'package:followup/app/data/models/retourOperation.dart';
import 'package:followup/app/modules/home/controllers/home_controller.dart';
import 'package:followup/app/modules/operation/controllers/operation_controller.dart';
import 'package:followup/app/routes/app_pages.dart';
import 'package:followup/utils/assets.dart';
import 'package:followup/utils/size.dart';
import 'package:followup/widgets/reusableButton.dart';
import 'package:followup/widgets/spaces.dart';

class ReturnScreen extends GetView<OperationController> {
  final retourOperatorKey = GlobalKey<FormState>().obs;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: Theme.of(context).iconTheme.color,
            ),
            onPressed: () {
              Get.back();
            },
          ),
          title: Container(
            child: Image.asset(
              logo_back,
              height: 80,
            ),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Container(
          height: double.infinity,
          alignment: Alignment.center,
          width: MediaQuery.of(context).size.width,
          color: const Color.fromARGB(255, 241, 241, 241),
          child: SingleChildScrollView(
              child: Container(
                  margin: const EdgeInsets.all(15),
                  padding: const EdgeInsets.all(15),
                  width: MediaQuery.of(context).size.width,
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
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                      bottomRight: Radius.circular(10),
                      bottomLeft: Radius.circular(10),
                    ),
                  ),
                  child: Column(children: [
                    Container(
                        width: width,
                        child: Text(
                          "Entrer la quantité".tr,
                          style: const TextStyle(
                              fontFamily: AppTheme.fontPoppinsMedium,
                              fontSize: 15.0,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500),
                        )),
                    kSpaceHor10,
                    Container(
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
                      child: Form(
                        key: retourOperatorKey.value,
                        child: TextFormField(
                          validator: (value) => value!.isEmpty
                              ? "fill the input is required"
                              : null,
                          controller: controller.controllerQteReturned,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            hintText: "1000",
                            hintStyle: TextStyle(
                              color: Colors.grey,
                              fontSize: Dimens.text_size_xsmal,
                              fontFamily: AppTheme.fontPoppinsMedium,
                            ),
                            filled: true,
                            fillColor: Colors.transparent,
                            labelStyle: TextStyle(
                                fontSize: Dimens.text_size_small,
                                fontWeight: FontWeight.w400,
                                fontFamily: AppTheme.fontPoppinsMedium),
                            focusedBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                borderSide:
                                    BorderSide(color: Colors.transparent)),
                            enabledBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                borderSide: BorderSide.none),
                            errorBorder: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                borderSide:
                                    BorderSide(color: Colors.transparent)),
                            border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                                borderSide: BorderSide.none),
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
                          "Sélectionner le client".tr,
                          style: const TextStyle(
                              fontFamily: AppTheme.fontPoppinsMedium,
                              fontSize: 15.0,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500),
                        )),
                    kSpaceHor10,
                    Obx(() {
                      if (controller.isLoading.value ||
                          controller.destinataireList.isEmpty) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      if (controller.destinataireList.isNotEmpty) {
                        controller.destinationValue.value =
                            controller.destinataireList[0];
                        return Container(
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
                          child: InputDecorator(
                            decoration:
                                AppTheme.inputDecorationEditTextField("", null),
                            child:
                                StatefulBuilder(builder: (context, setState) {
                              return DropdownButtonHideUnderline(
                                child: DropdownButton<Destinataire>(
                                  // isDense: true,
                                  //hint:  Text(snapshot.data!.firstWhere((element) => element.id == vehicule!.agencyId!).managerName!),
                                  value: controller.destinationValue.value,
                                  onChanged: (newValue) {
                                    setState(() {
                                      controller.destinationValue.value =
                                          newValue!;
                                    });
                                  },
                                  items: controller.destinataireList
                                      .map((element) {
                                    return DropdownMenuItem<Destinataire>(
                                      value: element,
                                      child: Text(
                                        "${element.name}",
                                        style: AppTheme.edit_text_style,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              );
                            }),
                          ),
                        );
                      }

                      return Container();
                    }),
                    kSpaceVert20,
                    Container(
                      width: 300,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ReusableButton(
                                title: 'Retour'.tr,
                                color: const Color.fromARGB(255, 6, 70, 122)
                                    .withOpacity(0.5),
                                onPress: () {
                                  Get.back();
                                }),
                          ),
                          kSpaceHor15,
                          Expanded(
                            child: ReusableButton(
                                title: 'Valider'.tr,
                                color: const Color.fromARGB(255, 6, 70, 122),
                                onPress: () {
                                  DateFormat formatter =
                                      DateFormat('yyyy-MM-dd');

                                  String formattedDate =
                                      formatter.format(DateTime.now());
                                  if (retourOperatorKey.value.currentState!
                                      .validate()) {
                                    if (controller.destinationValue.value ==
                                        Destinataire()) {
                                      final snackBar = SnackBar(
                                        backgroundColor: const Color.fromARGB(
                                            255, 221, 15, 15),
                                        content: const Text(
                                          'Saisie le destination',
                                          style: TextStyle(),
                                        ),
                                        action: SnackBarAction(
                                          label: 'ok',
                                          onPressed: () {
                                            Get.focusScope?.unfocus();

                                            // Some code to undo the change.
                                          },
                                        ),
                                      );

                                      // Find the ScaffoldMessenger in the widget tree
                                      // and use it to show a SnackBar.
                                      ScaffoldMessenger.of(Get.context!)
                                          .showSnackBar(snackBar);
                                    } else {
                                      controller.saveRoteurOperation(RetourOperation(
                                          quantiteRetour: int.parse(controller
                                              .controllerQteReturned.text),
                                          userId: controller
                                              .userinLocal.user.value.user!.id!,
                                          referenceColie: controller
                                              .homeController
                                              .colierInfo
                                              .value
                                              .reference
                                              .toString(),
                                          idFournisseur: controller
                                              .homeController
                                              .colierInfo
                                              .value
                                              .idFournisseur!,
                                          idDestinataire: controller
                                              .destinataireList[controller
                                                  .destinataireList
                                                  .indexWhere((p0) => p0.name == controller.destinationValue.value.name)]
                                              .id!,
                                          dateDeScan: formattedDate));
                                    }
                                  }
                                }),
                          ),
                        ],
                      ),
                    ),
                  ]))),
        ));
  }
}
