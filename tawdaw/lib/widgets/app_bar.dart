import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Routes/app_routes.dart';
import '../screens/buyer/Compte/controller/command_controller.dart';
import '../utils/colors.dart';
import '../utils/size.dart';
import '../utils/styles.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final CommandController commandController = Get.find();

  final String? title;

  final bool? leading;
  final Widget? actionButton;
  //page parameter to controll what to show in each page
  //page 0 means we are in advertisement we need to ad tabbar
  //page3 for profile and page 4 for conversation
  final GlobalKey<ScaffoldState>? scaffoldKey;

  MyAppBar({
    Key? key,
    this.leading,
    this.title,
    this.actionButton,
    this.scaffoldKey,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(55);

  @override
  Widget build(BuildContext context) {
    return leading == false
        ? AppBar(
            title: Text(
              "$title".tr,
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [actionButton ?? Container()],
          )
        : AppBar(
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios,
                color: Theme.of(context).iconTheme.color,
              ),
              onPressed: () {
                commandController.currentProcessIndex.value = 0;
                commandController.total.value = 0;
                Navigator.of(context).pop();
                // Get.back();
              },
            ),
            title: Text(
              "$title",
              style: TextStyle(
                fontFamily: "Poppins",
                fontWeight: FontWeight.w600,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [actionButton ?? Container()],
          );
  }
}
