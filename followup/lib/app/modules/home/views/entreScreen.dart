import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:followup/app/modules/operation/controllers/operation_controller.dart';
import 'package:followup/widgets/reusableButton.dart';

class EntreScreen extends GetView<OperationController> {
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
          title: Text(
            "Valid".tr,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).iconTheme.color,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Container(
          height: double.infinity,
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
                    Text(
                      'Modify personal information'.tr,
                      style: TextStyle(
                        color: Theme.of(context).iconTheme.color,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 60.0),
                          child: ReusableButton(
                              title: 'Valide'.tr,
                              color: Colors.green,
                              onPress: () {
                                controller.showDialogConfirm();
                              }),
                        ),
                      ],
                    ),
                  ]))),
        ));
  }
}
