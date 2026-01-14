import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tawdaw/screens/buyer/Categories/widget/categories.dart';
import 'package:tawdaw/screens/buyer/Messages/view/requests_screen.dart';

class ScreensTitle extends StatelessWidget {
  ScreensTitle({
    key,
    required this.title,
  });
  String title;
  @override
  Widget build(BuildContext context) {
    return Container(
        alignment: Alignment.centerLeft,
        margin: const EdgeInsets.only(left: 20, right: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              alignment: Alignment.topLeft,
              child: Text(
                "$title".tr,
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w500,
                  fontSize: 15.0,
                  color: Theme.of(context).textTheme.headline1!.color,
                  //  fontSize: 15,
                ),
              ),
            ),
          ],
        ));
  }
}
