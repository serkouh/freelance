import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:get/get.dart';

import '../../../../../widgets/spaces.dart';

class PolicyTermsWidget extends StatelessWidget {
  const PolicyTermsWidget({key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Privacy Policy | Terms of Use | Cookies Policy'.tr,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.w500,
            fontSize: 12.0,
            color: Theme.of(context).iconTheme.color,
          ),
        ),
        Text(
          'Copyright ©  Promotion Deal 2023. All Rights Reserved.'.tr,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.w500,
            fontSize: 12.0,
            color: Theme.of(context).iconTheme.color,
          ),
        ),
        kSpaceVert50,
      ],
    );
  }
}
