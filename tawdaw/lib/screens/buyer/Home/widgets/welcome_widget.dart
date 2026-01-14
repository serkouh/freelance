import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:tawdaw/screens/buyer/Home/widgets/searchbar.dart';

import '../../../../services/auth_service.dart';
import '../../../../utils/assets.dart';
import '../../../../widgets/app_bar.dart';
import '../../../../widgets/spaces.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../widgets/tawdawappbar.dart';

class WelcomeWidget extends StatefulWidget {
  WelcomeWidget({
    Key? key,
    this.icon,
    this.title,
  }) : super(key: key);

  var icon;
  var title;
  @override
  State<WelcomeWidget> createState() => _WelcomeWidgetState();
}

class _WelcomeWidgetState extends State<WelcomeWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(20))),
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.only(top: 60, left: 20, right: 10),
        child: Column(
          children: [
            TawDawAppBar(),
            kSpaceVert20,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  alignment: Alignment.topLeft,
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Greetings '.tr +
                              "${Get.find<AuthService>().user.value.userData == null ? 'guest'.tr : Get.find<AuthService>().user.value.userData!.name},",
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: 17,
                              color: Theme.of(context).iconTheme.color,
                              fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Browse New Products'.tr,
                          style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: 12,
                              color: Theme.of(context).iconTheme.color,
                              fontWeight: FontWeight.w400),
                        ),
                      ]),
                ),
              ],
            ),
          ],
        ));
  }
}
