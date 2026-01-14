import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../Provider/dio_client.dart';
import '../../../../../Routes/app_routes.dart';
import '../../../../../services/auth_service.dart';
import '../../../../auth/controller/auth_controller.dart';
import '../../../Categories/controller/categories_controller.dart';
import '../../../../../utils/assets.dart';
import '../../../../../widgets/CachedNetworkImage.dart';
import '../../../../../widgets/spaces.dart';
import '../../../Products/controller/Product_controller.dart';
import '../../controller/compt_controller.dart';
import '../Command/widget/likedProducts.dart';
import 'EditProfileScreen.dart';
import 'package:dio/dio.dart' as dioPack;
import 'package:http/http.dart' as http;

class ProfileScreen extends GetView<CompteController> {
  final ProductsController productsController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Theme.of(context).backgroundColor,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //    AppBarWidget(),
            UserWidget(),
            kSpaceVert20,

            BioWidget(),
            kSpaceVert20,
            kSpaceVert20,

            const EditAndSetting(),
            kSpaceVert20, DeleteAcount(),
            kSpaceVert20,
            productsController.favoriteProducts.isEmpty
                ? Container()
                : ProductsLiked(),

            kSpaceVert20,
          ],
        ),
      ),
    );
  }
}

class UserWidget extends StatelessWidget {
  UserWidget({key});
  final AuthService authService = Get.find();
  final AuthController authController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Container(
                height: 100,
                width: MediaQuery.of(context).size.width,
                child: Animate(
                  effects: const [
                    BlurEffect(
                        begin: Offset(9, 9),
                        end: Offset(0, 0),
                        duration: Duration(milliseconds: 700))
                  ],
                  child: GestureDetector(
                    onTap: () async {
                      await authController.managePicker();
                    },
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Obx(() {
                          if (authController.isLoading.value) {
                            return Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          return CachedNetImage(
                            url: authService.user.value.userData!.buyer!.media!
                                    .isNotEmpty
                                ? "${authService.user.value.userData!.buyer!.media?.first.originalUrl}"
                                : "",
                            height: 100,
                            width: 100,
                            borderRadius: BorderRadius.circular(50),
                            boxShadow: BoxShadow(
                              color: Theme.of(context).shadowColor,
                              offset: const Offset(
                                0.0,
                                7.0,
                              ),
                              blurRadius: 10.0,
                              spreadRadius: 0.0,
                            ),
                            fit: BoxFit.cover,
                          );
                        }),
                        Image.asset(
                          KEdit,
                          width: 30,
                        )
                      ],
                    ),
                  ),
                )),
          ),
          kSpaceHor20,
          Obx(() {
            if (authController.isLoading.value) {
              return Expanded(
                flex: 4,
                child: Shimmer.fromColors(
                  baseColor: Color.fromARGB(255, 243, 241, 241),
                  highlightColor: Color.fromARGB(255, 161, 161, 159),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Animate(
                        effects: const [
                          BlurEffect(
                              begin: Offset(9, 9),
                              end: Offset(0, 0),
                              duration: Duration(milliseconds: 300))
                        ],
                        child: Container(
                          child: Text(
                            "name".tr,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w700,
                                fontSize: 23.0,
                                color: Theme.of(context).iconTheme.color
                                //  fontSize: 15,
                                ),
                          ),
                        ),
                      ),
                      Animate(
                        effects: const [
                          BlurEffect(
                              begin: Offset(9, 9),
                              end: Offset(0, 0),
                              duration: Duration(milliseconds: 300))
                        ],
                        child: Container(
                          child: Text(
                            "company name".tr,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w500,
                                fontSize: 12.0,
                                color: Theme.of(context).iconTheme.color
                                //  fontSize: 15,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Expanded(
              flex: 4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Animate(
                    effects: const [
                      BlurEffect(
                          begin: Offset(9, 9),
                          end: Offset(0, 0),
                          duration: Duration(milliseconds: 300))
                    ],
                    child: Container(
                      alignment: Alignment.topLeft,
                      child: Text(
                        authService.user.value.userData!.name ?? "",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w700,
                            fontSize: 23.0,
                            color: Theme.of(context).iconTheme.color
                            //  fontSize: 15,
                            ),
                      ),
                    ),
                  ),
                  Animate(
                    effects: const [
                      BlurEffect(
                          begin: Offset(9, 9),
                          end: Offset(0, 0),
                          duration: Duration(milliseconds: 300))
                    ],
                    child: Container(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        "${authService.user.value.userData!.buyer!.companyName != "null" ? authService.user.value.userData!.buyer!.companyName : ""}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                            fontSize: 12.0,
                            color: Theme.of(context).iconTheme.color
                            //  fontSize: 15,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          })
        ],
      ),
    );
  }
}

class EditAndSetting extends StatelessWidget {
  const EditAndSetting({key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: MediaQuery.of(context).size.width,
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: InkWell(
              onTap: () {
                Get.to(() => EditProfileScreen());
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).shadowColor,
                        offset: const Offset(
                          0.0,
                          3.0,
                        ),
                        blurRadius: 2.0,
                        spreadRadius: 0.0,
                      ), //BoxShadow
                    ],
                    borderRadius: const BorderRadius.all(Radius.circular(20))),
                height: 50,
                // width: double.infinity,
                alignment: Alignment.center,
                // margin: const EdgeInsets.symmetric(horizontal: 24.0),
                // padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'Edit profile'.tr,
                  maxLines: 1,
                  style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).iconTheme.color,
                      fontSize: 15.0),
                ),
              ),
            ),
          ),
          kSpaceHor10,
          // Expanded(
          //   flex: 1,
          //   child: Container(
          //     decoration: BoxDecoration(
          //         color: Theme.of(context).cardColor,
          //         boxShadow: [
          //           BoxShadow(
          //             color: Theme.of(context).shadowColor,
          //             offset: const Offset(
          //               0.0,
          //               3.0,
          //             ),
          //             blurRadius: 2.0,
          //             spreadRadius: 0.0,
          //           ), //BoxShadow
          //         ],
          //         borderRadius: const BorderRadius.all(Radius.circular(20))),
          //     height: 50,

          //     // width: double.infinity,
          //     alignment: Alignment.center,
          //     // margin: const EdgeInsets.symmetric(horizontal: 24.0),
          //     // padding: const EdgeInsets.symmetric(horizontal: 24.0),
          //     child: IconButton(
          //       icon: const Icon(Icons.settings),
          //       onPressed: () {},
          //       color: Theme.of(context).iconTheme.color,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}

class DeleteAcount extends StatelessWidget {
  const DeleteAcount({key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: MediaQuery.of(context).size.width,
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: InkWell(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(20.0), // Add border radius
                      ),
                      content: Container(
                          height: 85,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.delete,
                                      color: Colors.red,
                                      size: 25), // Add delete icon
                                  SizedBox(width: 8),
                                  Text(
                                    'Delete Account'.tr,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight:
                                          FontWeight.bold, // Make the text bold
                                      fontSize: 18, // Increase font size
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Text(
                                'Are you sure you want to delete your account?'
                                    .tr,
                                style: TextStyle(color: Colors.black),
                              ),
                            ],
                          )),
                      actions: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop(); // Close the dialog
                              },
                              child: Text('Cancel'.tr,
                                  style: TextStyle(color: Colors.grey)),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                String? token =
                                    Get.find<AuthService>().user.value.token;

                                final url = Uri.parse(
                                    'https://app.tawdaw.com/api/removeAccount');
                                final headers = <String, String>{
                                  'Authorization': 'Bearer $token',
                                };
                                try {
                                  final response =
                                      await http.delete(url, headers: headers);
                                  print(response.body);
                                  if (jsonDecode(response.body)["code"]
                                              .toString() ==
                                          "200" ||
                                      jsonDecode(response.body)["code"]
                                              .toString() ==
                                          "201") {
                                    // Account deleted successfully, show success toast
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text("Compte bien supprimé".tr),
                                      ),
                                    );
                                    Get.offNamed(Routes.LOGIN);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            "Impossible de supprimer le compte"
                                                .tr),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          "Impossible de supprimer le compte"
                                              .tr),
                                    ),
                                  );
                                }
                              },
                              child: Text('Delete'.tr),
                              style: ElevatedButton.styleFrom(
                                primary: Colors
                                    .red, // Change confirm button color to red
                                onPrimary:
                                    Colors.white, // Change text color to white
                              ),
                            ),
                          ],
                        )
                      ],
                    );
                  },
                );
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.red,
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).shadowColor,
                        offset: const Offset(
                          0.0,
                          3.0,
                        ),
                        blurRadius: 2.0,
                        spreadRadius: 0.0,
                      ), //BoxShadow
                    ],
                    borderRadius: const BorderRadius.all(Radius.circular(20))),
                height: 50,
                // width: double.infinity,
                alignment: Alignment.center,
                // margin: const EdgeInsets.symmetric(horizontal: 24.0),
                // padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  'Delete Account'.tr,
                  maxLines: 1,
                  style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontSize: 15.0),
                ),
              ),
            ),
          ),
          kSpaceHor10,
        ],
      ),
    );
  }
}

class BioWidget extends StatelessWidget {
  BioWidget({key});
  final AuthService authService = Get.find();
  final AuthController authController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (authController.isLoading.value) {
        return Shimmer.fromColors(
          baseColor: Color.fromARGB(255, 243, 241, 241),
          highlightColor: Color.fromARGB(255, 161, 161, 159),
          child: Container(
            alignment: Alignment.bottomLeft,
            margin: const EdgeInsets.only(
              left: 20,
            ),
            child: Text(
              "email@gmail.com \n+212XXXXXXXX\nCity Address}",
              textAlign: TextAlign.start,
              style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w500,
                  fontSize: 12.0,
                  color: Theme.of(context).iconTheme.color
                  //  fontSize: 15,
                  ),
            ),
          ),
        );
      }
      return Container(
        alignment: Alignment.topLeft,
        margin: const EdgeInsets.only(
          left: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${authService.user.value.userData!.email}",
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w500,
                fontSize: 12.0,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
            SizedBox(height: 5), // Add space of 5 pixels
            Text(
              "${authService.user.value.userData!.buyer!.phoneNumber}",
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w500,
                fontSize: 12.0,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
            SizedBox(height: 5),
            Text(
              "${authService.user.value.userData!.buyer!.city != null ? authService.user.value.userData!.buyer!.city : ''} ${authService.user.value.userData!.buyer!.address == 'null' ? authService.user.value.userData!.buyer!.address : ''}",
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w500,
                fontSize: 12.0,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
          ],
        ),
      );
    });
  }
}
