import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:tawdaw/routes/app_routes.dart';
import 'package:tawdaw/screens/buyer/Home/widgets/searchbar.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/assets.dart';

class TawDawAppBar extends StatelessWidget {
  TawDawAppBar({key, this.leading});

  bool? leading;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        leading == true
            ? Expanded(
                flex: 1,
                child: IconButton(
                    padding: EdgeInsets.only(top: 10),
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_ios)),
              )
            : SizedBox(),
        Expanded(
          flex: 2,
          child: Container(
            alignment: Alignment.center,
            child: GestureDetector(
              onTap: () => Get.offNamedUntil(Routes.HOME, (route) => true),
              child: Image.asset(
                "$KWhiteLogoPath",
                //color: Theme.of(context).iconTheme.color,
                width: 60,
              ).animate().fade().moveX(
                  begin: 9,
                  end: 0,
                  duration: const Duration(milliseconds: 500)),
            ),
          ),
        ),
        Expanded(flex: 6, child: SearchBarWidget()),
        Expanded(
          flex: leading == true ? 2 : 1,
          child: Container(
            alignment: Alignment.topRight,
            child: RawMaterialButton(
              onPressed: () async {
                String telephoneNumber = '+212620652006';
                String telephoneUrl = "tel:$telephoneNumber";
                try {
                  await launchUrl(Uri.parse(telephoneUrl));
                } catch (r) {
                  print(r);
                }
              },
              elevation: 10.0,
              fillColor: Theme.of(context).hoverColor,
              padding: const EdgeInsets.all(7.0),
              shape: const CircleBorder(),
              child: const Icon(
                Icons.phone,
                size: 30.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
