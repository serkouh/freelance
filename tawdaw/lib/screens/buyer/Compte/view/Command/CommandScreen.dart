import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:get/get.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tawdaw/screens/buyer/Compte/view/Command/widget/commandsList.dart';
import 'package:tawdaw/screens/buyer/Compte/view/Command/widget/likedProducts.dart';
import 'package:tawdaw/screens/buyer/Compte/view/Command/widget/orderTitle.dart';

import '../../../../../routes/app_routes.dart';
import '../../../Categories/controller/categories_controller.dart';
import '../../../../../utils/size.dart';
import '../../../../../widgets/spaces.dart';
import '../../../Products/controller/Product_controller.dart';
import '../../controller/command_controller.dart';

class CommandScreen extends GetView<CommandController> {
  final ProductsController productsController = Get.find();

  @override
  Widget build(BuildContext context) {
    Get.lazyPut<CommandController>(
      () => CommandController(),
    );
    return Scaffold(
        body: SingleChildScrollView(
      child: Container(
          alignment: Alignment.topCenter,
          // padding: EdgeInsets.only(top: 80),
          height: height,
          decoration: BoxDecoration(
              color: Theme.of(context).backgroundColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              )),
          child: Column(
            children: [
              kSpaceVert20,
              // OrderTitle(
              //   title: "My orders",
              // ),
              kSpaceVert20,
              InkWell(
                onTap: () {
                  controller.getBuyerPendignCommands();
                  Navigator.push(
                      context,
                      PageTransition(
                          type: PageTransitionType.leftToRight,
                          duration: Duration(milliseconds: 1000),
                          child: CommandsListScreen(
                            cmdType: 0,
                            commandsList: controller.allCommandsInProgress,
                          )));
                },
                child: Container(
                  height: 60,
                  width: width,
                  alignment: Alignment.center,
                  margin:
                      const EdgeInsets.symmetric(vertical: 5.0, horizontal: 5),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 2,
                          child: Icon(
                            Icons.timelapse_rounded,
                            color: Colors.blue,
                          )),
                      Expanded(
                          flex: 6,
                          child: Text(
                            'pinding orders'.tr,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).iconTheme.color,
                                fontSize: 15.0),
                          )),
                      Expanded(
                          flex: 1,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: Theme.of(context).iconTheme.color,
                          ))
                    ],
                  ),
                ),
              ),

              InkWell(
                onTap: () {
                  controller.getBuyerConfirmedCommands();
                  Navigator.push(
                      context,
                      PageTransition(
                          type: PageTransitionType.leftToRight,
                          duration: Duration(milliseconds: 1000),
                          child: CommandsListScreen(
                            cmdType: 1,
                            commandsList: controller.allcompletedCommands,
                          )));
                },
                child: Container(
                  height: 60,
                  width: width,
                  alignment: Alignment.center,
                  margin:
                      const EdgeInsets.symmetric(vertical: 5.0, horizontal: 5),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 2,
                          child: Icon(
                            Icons.done_outline_rounded,
                            color: Colors.green,
                          )),
                      Expanded(
                          flex: 6,
                          child: Text(
                            'Confirmed orders'.tr,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).iconTheme.color,
                                fontSize: 15.0),
                          )),
                      Expanded(
                          flex: 1,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: Theme.of(context).iconTheme.color,
                          ))
                    ],
                  ),
                ),
              ),

              InkWell(
                onTap: () {
                  controller.getBuyerNonConfirmedCommands();
                  Navigator.push(
                      context,
                      PageTransition(
                          type: PageTransitionType.leftToRight,
                          duration: Duration(milliseconds: 1000),
                          child: CommandsListScreen(
                            cmdType: 2,
                            commandsList: controller.allcompletedCommands,
                          )));
                },
                child: Container(
                  height: 60,
                  width: width,
                  alignment: Alignment.center,
                  margin:
                      const EdgeInsets.symmetric(vertical: 5.0, horizontal: 5),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 2,
                          child: Icon(
                            Icons.close,
                            color: Colors.red,
                          )),
                      Expanded(
                          flex: 6,
                          child: Text(
                            'Closed orders'.tr,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).iconTheme.color,
                                fontSize: 15.0),
                          )),
                      Expanded(
                          flex: 1,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: Theme.of(context).iconTheme.color,
                          ))
                    ],
                  ),
                ),
              ),

              InkWell(
                onTap: () {
                  controller.getBuyerHistoryCommands();

                  // Get.toNamed(Routes.COMMAND_HISTORY,) ;
                  Navigator.push(
                      context,
                      PageTransition(
                          type: PageTransitionType.leftToRight,
                          duration: Duration(milliseconds: 1000),
                          child: CommandsListScreen(
                            cmdType: 3,
                            commandsList: controller.allBuyerCommandsHistory,
                          )));
                },
                child: Container(
                  height: 60,
                  width: width,
                  alignment: Alignment.center,
                  margin:
                      const EdgeInsets.symmetric(vertical: 5.0, horizontal: 5),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 2,
                          child: Icon(
                            Icons.history,
                            color: Theme.of(context).iconTheme.color,
                          )),
                      Expanded(
                          flex: 6,
                          child: Text(
                            'Order history'.tr,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w800,
                                color: Theme.of(context).iconTheme.color,
                                fontSize: 15.0),
                          )),
                      Expanded(
                          flex: 1,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: Theme.of(context).iconTheme.color,
                          ))
                    ],
                  ),
                ),
              ),
              kSpaceVert20,
              kSpaceVert20,
              productsController.favoriteProducts.isEmpty
                  ? Container()
                  : ProductsLiked()
            ],
          )),
    ));
  }
}
