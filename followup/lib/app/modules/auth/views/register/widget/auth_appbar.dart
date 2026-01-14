import 'package:followup/utils/size.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:get/get.dart';

class AuthAppBar extends StatelessWidget {
  AuthAppBar({this.title, this.back});
  String? title;
  bool? back;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height / 4,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
          // gradient: LinearGradient(
          //   begin: Alignment.topRight,
          //   end: Alignment.topLeft,
          //   colors: [
          //     Color.fromARGB(255, 223, 36, 82),
          //     Color.fromARGB(255, 199, 13, 58),
          //     Color.fromARGB(255, 199, 13, 58),
          //   ],
          // ),
          ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          back == false
              ? Container()
              : IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
          Text(
            '$title'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w500,
              fontSize: 25.0,
              color: const Color.fromARGB(255, 255, 255, 255),
            ),
          ),
          back == false
              ? Container()
              : IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.arrow_back_ios,
                    color: Colors.transparent,
                    size: 30,
                  ),
                ),
        ],
      ),
    );
  }
}
