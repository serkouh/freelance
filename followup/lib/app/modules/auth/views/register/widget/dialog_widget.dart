import 'package:followup/widgets/reusableButton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

showDialogWidet(context, title, description, buttonTitle, onDone) {
  return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
            alignment: Alignment.center,
            backgroundColor: Theme.of(context).backgroundColor,
            title: Text(
              "$title".tr,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyText1,
            ),
            content: Text(
              "$description".tr,
              style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 15.0,
                  color: Theme.of(context).iconTheme.color,
                  fontWeight: FontWeight.w300),
            ),
            actions: [
              Container(
                width: double.infinity,
                height: 40,
                alignment: Alignment.center,
                child: ReusableButton(onPress: onDone, title: '$buttonTitle'),
              ),
            ]);
      });
}
