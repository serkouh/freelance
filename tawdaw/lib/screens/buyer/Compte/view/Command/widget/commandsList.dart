import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../../models/Command.dart';
import '../../../../../../models/commandState.dart';
import '../../../../../../services/auth_service.dart';
import '../../../../../../utils/size.dart';
import '../../../../../../widgets/spaces.dart';
import '../../../../../../widgets/tawdawappbar.dart';
import '../../../controller/command_controller.dart';
import '../commandinProgress.dart';

class CommandsListScreen extends GetView<CommandController> {
  CommandsListScreen({key, this.cmdType, this.commandsList});

  int? cmdType;
  RxList? commandsList;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).backgroundColor,
        appBar: AppBar(
          centerTitle: false,
          leading: IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: Icon(
                Icons.arrow_back_ios,
                color: Color.fromARGB(255, 1, 0, 26),
              )),
          elevation: 0,
          title: Text(
            cmdType == 0
                ? "pinding orders".tr
                : cmdType == 1
                    ? "Confirmed orders".tr
                    : cmdType == 2
                        ? "Closed orders".tr
                        : "Order history".tr,
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: Colors.black,
              fontFamily: "Poppins",
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              )),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Container(
                  //     padding:
                  //         const EdgeInsets.only(top: 60, left: 20, right: 10),
                  //     child: TawDawAppBar(
                  //       leading: true,
                  //     )),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return Shimmer.fromColors(
                        baseColor: Color.fromARGB(255, 243, 241, 241),
                        highlightColor: Color.fromARGB(255, 161, 161, 159),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                "Orders".tr,
                                style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15.0,
                                    color: Theme.of(context)
                                        .textTheme
                                        .headline1!
                                        .color),
                              ),
                            ),
                            for (var i = 0; i < 10; i++)
                              Container(
                                  height: 70,
                                  width: double.infinity,
                                  margin: EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 10),
                                  decoration: BoxDecoration(
                                      color: Colors.amber,
                                      borderRadius: BorderRadius.circular(20)))
                          ],
                        ),
                      );
                    }
                    if (commandsList!.isEmpty) {
                      return Container(
                        alignment: Alignment.center,
                        margin: EdgeInsets.symmetric(vertical: 200),
                        child: Text(
                          "There is no order".tr,
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                            fontSize: 18.0,
                            color: Theme.of(context).iconTheme.color,
                            //  fontSize: 15,
                          ),
                        ),
                      );
                    }
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        kSpaceVert20,
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            ' ${commandsList!.length}' + ' Order'.tr,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w700,
                                color: Color.fromARGB(255, 129, 129, 129),
                                fontSize: 20.0),
                          ),
                        ),
                        ListView.builder(
                          reverse: true,
                          itemCount: commandsList!.length,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemBuilder: (ctx, index) {
                            Command command = commandsList![index];
                            // Create a DateFormat instance with your desired format
                            DateFormat formatter =
                                DateFormat('yyyy-MM-dd HH:mm');

// Format the DateTime object
                            String formattedDate =
                                formatter.format(command.dateCmd!);
                            // var dateCmd =
                            //     "${command.dateCmd!.year}/${command.dateCmd!.month}/${command.dateCmd!.day}";
                            // var timeCmd =
                            //     "${command.dateCmd!.hour}:${command.dateCmd!.minute}";
                            return InkWell(
                              onTap: () {
                                //        categoriesController.SelectedSousCategory.value = index;
                                //         categoriesController
                                // .getAllProducts(categoriesController.SelectedSousCategory.value);
                                controller.cmdDetails.value = CommandState();
                                controller.getBuyerCommandState(
                                    command.id.toString());
                                Navigator.push(
                                    context,
                                    PageTransition(
                                        type: PageTransitionType.leftToRight,
                                        duration: Duration(milliseconds: 1000),
                                        child: CommandInProgress(
                                            cmdType: cmdType,
                                            command: command)));
                              },
                              child: Container(
                                width: width,
                                alignment: Alignment.center,
                                margin: const EdgeInsets.symmetric(
                                    vertical: 10.0, horizontal: 20),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10.0, horizontal: 10),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Theme.of(context).shadowColor,
                                        offset: const Offset(
                                          0.0,
                                          6.0,
                                        ),
                                        blurRadius: 10.0,
                                        spreadRadius: 0.0,
                                      ), //BoxShadow
                                    ],
                                    color: Theme.of(context).cardColor),
                                child: Row(
                                  children: [
                                    Expanded(
                                        flex: 6,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Order'.tr + ' ${command.id}',
                                              textAlign: TextAlign.left,
                                              style: TextStyle(
                                                  fontFamily: "Poppins",
                                                  fontWeight: FontWeight.w700,
                                                  color: Theme.of(context)
                                                      .iconTheme
                                                      .color,
                                                  fontSize: 17.0),
                                            ),
                                            kSpaceVert10,
                                            Text(
                                              "Products".tr +
                                                  ' ${command.cmdProducts?.length}',
                                              textAlign: TextAlign.left,
                                              style: TextStyle(
                                                  fontFamily: "Poppins",
                                                  fontWeight: FontWeight.w800,
                                                  color: Theme.of(context)
                                                      .focusColor,
                                                  fontSize: 15.0),
                                            ),
                                          ],
                                        )),
                                    Expanded(
                                        flex: 4,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${formattedDate} ',
                                              textAlign: TextAlign.left,
                                              style: TextStyle(
                                                  fontFamily: "Poppins",
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.grey,
                                                  fontSize: 12.0),
                                            ),
                                            kSpaceVert10,
                                            if (Get.find<AuthService>()
                                                    .user
                                                    .value
                                                    .token
                                                    .toString() !=
                                                "null")
                                              Text(
                                                '${command.price} ' + 'Dh'.tr,
                                                textAlign: TextAlign.left,
                                                style: TextStyle(
                                                    fontFamily: "Poppins",
                                                    fontWeight: FontWeight.w800,
                                                    color: Colors.green,
                                                    fontSize: 17.0),
                                              ),
                                          ],
                                        ))
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  }),
                  kSpaceVert20
                ],
              )),
        ));
  }
}

Widget OrderWidget(BuildContext context, String title, {required color}) {
  return Row(
    children: [
      kSpaceHor20,
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "$title",
            style: TextStyle(
              fontFamily: "Poppins",
              fontSize: 20,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      )
    ],
  );
}
