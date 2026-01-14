import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:followup/app/data/models/colierInfo_model.dart';
import 'package:followup/app/modules/home/controllers/home_controller.dart';
import 'package:followup/utils/assets.dart';
import 'package:followup/widgets/reusableButton.dart';
import 'package:followup/widgets/spaces.dart';

import '../../../routes/app_pages.dart';
import '../controllers/operation_controller.dart';

class OperationView extends GetView<OperationController> {
  OperationView({Key? key}) : super(key: key);
  HomeController homeController = Get.put(HomeController());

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
            height: 60,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        height: double.infinity,
        alignment: Alignment.center,
        color: const Color.fromARGB(255, 241, 241, 241),
        child: SingleChildScrollView(
          child: Obx(
            () {
              // if (homeController.colierInfo.value == ColierInfo() &&
              //     homeController.isLoading.value) {
              //   return Center(
              //     child: CircularProgressIndicator(),
              //   );
              // }
              if (homeController.colierInfo.value.reference != null) {
                return Container(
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
                  child: Column(
                    children: [
                      Container(
                        alignment: Alignment.topLeft,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          'Désignation : ${homeController.colierInfo.value.designation}'.tr,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: Theme.of(context).iconTheme.color,
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Container(
                        alignment: Alignment.topLeft,
                        margin: EdgeInsets.only(bottom: 10),
                        child: Text(
                          'Fournisseur : ${homeController.colierInfo.value.Fournisseur}'.tr,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: Theme.of(context).iconTheme.color,
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Container(
                        alignment: Alignment.topLeft,
                        margin: EdgeInsets.only(bottom: 10),
                        child: Text(
                          'Quantité Unitaire : ${homeController.colierInfo.value.qteUnitaire}'.tr,
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: Theme.of(context).iconTheme.color,
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      kSpaceVert20,
                      Row(
                        children: [
                          Expanded(
                            child: ReusableButton(
                                title: 'Validate'.tr,
                                color: Colors.green,
                                onPress: () {
                                  controller.showDialogConfirm();
                                }),
                          ),
                          const SizedBox(width: 5.0),
                          Expanded(
                            child: ReusableButton(
                                title: 'Invalidate'.tr,
                                color: Colors.red,
                                onPress: () {
                                  // controller.showNonConfirmDialog();
                                }),
                          ),
                          const SizedBox(width: 5.0),
                          Expanded(
                            child: ReusableButton(
                                title: 'Cancel'.tr,
                                color: Colors.blue,
                                onPress: () {
                                  Get.offNamedUntil(Routes.HOME, (route) => false);
                                }),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }
              if (homeController.colierInfo.value == ColierInfo()) {
                return Container(
                  alignment: Alignment.center,
                  margin: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Colis introuvable'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).iconTheme.color,
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                );
              }
              return Center(
                child: CircularProgressIndicator(),
              );
            },
          ),
        ),
      ),
    );
  }
}
