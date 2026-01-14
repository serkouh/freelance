import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:get/get.dart';
import 'package:tawdaw/screens/buyer/cart/controller/cart_controller.dart';

import '../../../../widgets/spaces.dart';

Widget ExpandedButton(
    {required String title,
    required Null Function() onPressed,
    required IconData iconBotton}) {
  final CartController cartController = Get.find();
  return Obx(() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      child: ElevatedButton(
        style: ButtonStyle(
          padding: MaterialStateProperty.all(
              EdgeInsets.symmetric(vertical: 10, horizontal: 5)),
          foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
          backgroundColor: MaterialStateProperty.all<Color>(
            const Color.fromARGB(255, 237, 81, 7),
          ),
          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
            const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(20.0),
              ),
            ),
          ),
          minimumSize: MaterialStateProperty.all<Size>(
            const Size(100, 50),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(iconBotton),
            kSpaceHor10,
            cartController.isLoading.value && title == "Ajouter au panier"
                ? CircularProgressIndicator(
                    color: Colors.white,
                  )
                : Text(
                    "$title".tr,
                    style: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
          ],
        ),
      ),
    );
  });
}
