import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../../services/auth_service.dart';
import '../../../../../auth/controller/auth_controller.dart';

class UserWidget extends StatelessWidget {
  UserWidget({key});
  var authService = Get.find<AuthService>().user.value;
  final AuthController authController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (authController.isLoading.value) {
        return Shimmer.fromColors(
            baseColor: Color.fromARGB(255, 243, 241, 241),
            highlightColor: Color.fromARGB(255, 161, 161, 159),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        alignment: Alignment.topLeft,
                        child: Text(
                          "name".tr,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w700,
                              fontSize: 15.0,
                              color: Theme.of(context).iconTheme.color
                              //  fontSize: 15,
                              ),
                        ),
                      ),
                      Container(
                        alignment: Alignment.bottomLeft,
                        child: Text(
                          "tawdaw@gmail.com \n+212XXXXXXX\nAddres City",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w500,
                              fontSize: 12.0,
                              color: Theme.of(context).iconTheme.color
                              //  fontSize: 15,
                              ),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ));
      }
      return Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  alignment: Alignment.topLeft,
                  child: Text(
                    "${authService.userData!.name}".tr,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w700,
                        fontSize: 15.0,
                        color: Theme.of(context).iconTheme.color
                        //  fontSize: 15,
                        ),
                  ),
                ),
                Container(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    "${authService.userData!.email} \n${authService.userData!.buyer!.phoneNumber}\n${authService.userData!.buyer!.address} ${authService.userData!.buyer!.city}",
                    textAlign: TextAlign.start,
                    style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        fontSize: 12.0,
                        color: Theme.of(context).iconTheme.color
                        //  fontSize: 15,
                        ),
                  ),
                )
              ],
            ),
          )
        ],
      );
    });
  }
}
