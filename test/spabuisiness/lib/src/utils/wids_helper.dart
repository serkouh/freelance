import 'package:flutter/material.dart';
import 'package:spabuisiness/src/constants/enums.dart';
import 'package:spabuisiness/src/utils/extensions/str_translation.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

abstract class WidsHelper {
  static void showSubExeeded(BuildContext context,
      {required ResourceType resourceType}) {
    String alertText = '';
    switch (resourceType) {
      case ResourceType.salon:
        alertText =
            "Vous avez dépassé le nombre maximum de créations de salons pour votre plan"
                .tr(context, listen: false);
      case ResourceType.staff:
        alertText =
            "Vous avez dépassé le nombre maximum de créations de personnel pour votre plan"
                .tr(context, listen: false);
      case ResourceType.service:
        alertText =
            "Vous avez dépassé le nombre maximum de créations de services pour votre plan"
                .tr(context, listen: false);
    }
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          backgroundColor: MainColor,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cancel_rounded,
                size: 50,
                color: Colors.white,
              ),
              SizedBox(height: 10),
              Text(
                alertText,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, // background color
                ),
                child: Text(
                  "D'accord".tr(context, listen: false),
                  style: TextStyle(
                    color: MainColor,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
