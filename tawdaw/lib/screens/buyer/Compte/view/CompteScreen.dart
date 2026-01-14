import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';
import 'package:tawdaw/screens/buyer/Compte/view/Command/CommandScreen.dart';
import 'package:tawdaw/screens/buyer/Compte/view/parameter/ParameterScreen.dart';
import 'package:tawdaw/screens/buyer/Messages/view/requests_screen.dart';

import '../../../../utils/assets.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/size.dart';
import '../../../../utils/styles.dart';
import '../../../../widgets/app_bar.dart';
import '../../../../widgets/spaces.dart';
import '../../../../widgets/tawdawappbar.dart';
import '../controller/compt_controller.dart';
import 'profile/profile_screen.dart';

class CompteScreen extends GetView<CompteController> {
  CompteScreen({
    key,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: DefaultTabController(
              length: 3,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: Theme.of(context).backgroundColor,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                          padding: const EdgeInsets.only(
                              top: 20, left: 20, right: 20),
                          child: TawDawAppBar()),
                      kSpaceVert20,
                      CompteOptions(),
                      kSpaceVert10,
                      CompteBuilder(),
                    ],
                  ),
                ),
              ),
            )),
      ),
    );
  }
}

class CompteOptions extends StatelessWidget {
  CompteOptions({
    key,
  });

  @override
  Widget build(BuildContext context) {
    return TabBar(
      tabs: [
        Tab(
          child: Text(
            "Order".tr,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w500,
              fontSize: 15.0,
              color: Theme.of(context).textTheme.headline3!.color,
              //  fontSize: 15,
            ),
          ),
        ),
        Tab(
          child: Text(
            "Profile".tr,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w500,
              fontSize: 15.0,
              color: Theme.of(context).textTheme.headline3!.color,
              //  fontSize: 15,
            ),
          ),
        ),
        Tab(
          child: Text(
            "Setting".tr,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontFamily: "Poppins",
              fontWeight: FontWeight.w500,
              fontSize: 15.0,
              color: Theme.of(context).textTheme.headline3!.color,
              //  fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

class CompteBuilder extends StatefulWidget {
  CompteBuilder({
    key,
  });
  @override
  State<CompteBuilder> createState() => _CompteBuilderState();
}

class _CompteBuilderState extends State<CompteBuilder> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      child: TabBarView(
        children: [
          CommandScreen(),
          ProfileScreen(),
          ParameterScreen(),
        ],
      ),
    );
  }
}
