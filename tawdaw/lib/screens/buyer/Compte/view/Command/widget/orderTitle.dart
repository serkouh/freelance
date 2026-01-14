import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';
import 'package:tawdaw/models/Command.dart';
import 'package:tawdaw/screens/buyer/Categories/widget/categories.dart';
import 'package:tawdaw/screens/buyer/Messages/view/requests_screen.dart';

class OrderTitle extends StatelessWidget {
  OrderTitle({key, this.command});
  Command? command;

  @override
  Widget build(BuildContext context) {
    // Create a DateFormat instance with your desired format
    DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm');

// Format the DateTime object
    String formattedDate = formatter.format(command!.dateCmd!);
    return Container(
        alignment: Alignment.centerLeft,
        margin: const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              alignment: Alignment.topLeft,
              child: Text(
                "Order".tr + " ${command!.id}",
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
            Container(
              alignment: Alignment.topLeft,
              child: Text(
                "$formattedDate",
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
