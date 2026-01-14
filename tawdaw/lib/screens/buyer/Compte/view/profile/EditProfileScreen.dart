import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:tawdaw/screens/auth/widgets/custom_auth_input.dart';
import 'package:tawdaw/widgets/spaces.dart';

import '../../../../../Values/AppTheme.dart';
import '../../../../../models/User.dart';
import '../../../../../services/auth_service.dart';
import '../../../../../utils/colors.dart';
import '../../../../../utils/size.dart';
import '../../../../../widgets/reusableButton.dart';
import '../../../../auth/controller/auth_controller.dart';

class EditProfileScreen extends GetView<AuthController> {
  var authService = Get.find<AuthService>().user.value;
  TextEditingController controllerEmail = TextEditingController();
  TextEditingController controllername = TextEditingController();
  TextEditingController controllerCompanyName = TextEditingController();
  TextEditingController controllerPhone = TextEditingController();
  TextEditingController controllerAddress = TextEditingController();
  TextEditingController controllerCity = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  TextEditingController controllerType = TextEditingController();

  final formkey = GlobalKey<FormState>();

  EditProfileScreen() {
    controllerEmail.text = authService.userData!.email.toString();
    controllerCompanyName.text =
        authService.userData!.buyer!.companyName.toString();
    descriptionController.text =
        authService.userData!.buyer!.description.toString();
    controllerCity.text = authService.userData!.buyer!.city.toString();
    controllerAddress.text = authService.userData!.buyer!.address.toString();
    controllerPhone.text = authService.userData!.buyer!.phoneNumber.toString();
    controllername.text = authService.userData!.name.toString();
  }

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
            "Edit".tr,
            style: TextStyle(
              fontFamily: AppTheme.fontPoppinsMedium,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).iconTheme.color,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Form(
            key: controller.editFormKey.value,
            child: Container(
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
                            fontFamily: AppTheme.fontPoppinsMedium,
                            color: Theme.of(context).iconTheme.color,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        kSpaceVert20,
                        CustomAuthInput(
                            labelColor: Theme.of(context).iconTheme.color,
                            height: 50,
                            labelHeight: 15,
                            label: "Email",
                            textEditingController: controllerEmail),
                        kSpaceVert20,
                        CustomAuthInput(
                            labelColor: Theme.of(context).iconTheme.color,
                            height: 50,
                            labelHeight: 15,
                            label: "Address",
                            textEditingController: controllerAddress),
                        kSpaceVert20,
                        CustomAuthInput(
                            labelColor: Theme.of(context).iconTheme.color,
                            height: 50,
                            labelHeight: 15,
                            // validator: (value) => value!.isEmpty ? "This entry must be filled".tr : null,
                            label: "Name",
                            textEditingController: controllername),
                        kSpaceVert20,
                        CustomAuthInput(
                            labelColor: Theme.of(context).iconTheme.color,
                            height: 50,
                            labelHeight: 15,
                            // validator: (value) => value!.length <10 ? "This number must be greater than <10".tr : null,
                            keyboardType: TextInputType.phone,
                            label: "Phone",
                            textEditingController: controllerPhone),
                        kSpaceVert20,
                        CustomAuthInput(
                            labelColor: Theme.of(context).iconTheme.color,
                            height: 50,
                            labelHeight: 15,
                            // validator: (value) => value!.isEmpty ? "This entry must be filled".tr : null,
                            label: "Description",
                            textEditingController: descriptionController),
                        kSpaceVert20,
                        CustomAuthInput(
                            labelColor: Theme.of(context).iconTheme.color,
                            height: 50,
                            labelHeight: 15,
                            // validator: (value) => value!.isEmpty ? "This entry must be filled".tr : null,
                            label: "Company Name",
                            textEditingController: controllerCompanyName),
                        kSpaceVert20,
                        CustomAuthInput(
                            labelColor: Theme.of(context).iconTheme.color,
                            // validator: (value) => value!.isEmpty ? "This entry must be filled".tr : null,
                            height: 50,
                            labelHeight: 15,
                            redOnly: false,
                            label: "City",
                            textEditingController: controllerCity),
                        kSpaceVert20,
                        kSpaceVert20,
                        controller.isLoading.value
                            ? Center(
                                child: LoadingAnimationWidget.flickr(
                                  leftDotColor:
                                      const Color.fromARGB(255, 20, 168, 194),
                                  rightDotColor: MyColors.whitePink,
                                  size: height * 0.05,
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 60.0),
                                child: ReusableButton(
                                    title: 'Edit'.tr,
                                    onPress: () {
                                      controller.editProfile(UserModel(
                                        email: controllerEmail.text,
                                        name: controllername.text,
                                        address: controllerAddress.text,
                                        city: controllerCity.text,
                                        companyName: controllerCompanyName.text,
                                        description: descriptionController.text,
                                        phoneNumber: controllerPhone.text,
                                      ));
                                    }),
                              ),
                      ]))),
            )));
  }
}
