import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:followup/Values/AppTheme.dart';

import '../utils/colors.dart';
import '../utils/size.dart';
import '../utils/textEditing.dart';

// ignore: must_be_immutable

class BottomSheetWidget extends StatelessWidget {
  BottomSheetWidget(
    this.scrollController, {
    Key? key,
    required this.title,
    required this.widget,
  }) : super(key: key);

  ScrollController scrollController;
  String title;
  Widget widget;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20), topRight: Radius.circular(20))),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    alignment: Alignment.centerRight,
                    child: Text("$title",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w600,
                          color: AppTheme.appColor,
                          fontSize: 18.0,
                        )),
                  ),
                  IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(
                        Icons.close,
                        color: Theme.of(context).iconTheme.color,
                      )),
                ],
              ),
            ),
            widget
          ],
        ),
      ),
    );
  }
}
