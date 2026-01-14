import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:get/get.dart';

import '../../../controller/command_controller.dart';
import '../../../../../../utils/colors.dart';

class ProcessNavBar extends StatefulWidget {
  ProcessNavBar({
    key,
  });
  @override
  State<ProcessNavBar> createState() => _ProcessNavBarState();
}

class _ProcessNavBarState extends State<ProcessNavBar> {
  final CommandController commandController = Get.find();

  @override
  Widget build(BuildContext context) {
    Widget buildProducts(
      BuildContext context,
      int index,
    ) =>
        // For example wrap with fade transition
        Container(
            width: 100,
            margin: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 5),
            padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10),
            decoration: BoxDecoration(
              color: commandController.currentProcessIndex == index
                  ? MyColors.blue
                  : Theme.of(context).cardColor,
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
              borderRadius: const BorderRadius.all(Radius.circular(20)),
            ),
            child: Container(
              child: Text(
                commandController.processParts[index],
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w800,
                    color: commandController.currentProcessIndex != index
                        ? Theme.of(context).iconTheme.color
                        : Colors.white,
                    fontSize: 12.0),
              ),
            ));

    return Container(
      height: 80,
      alignment: Alignment.center,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: commandController.processParts.length,
        itemBuilder: buildProducts,
      ),
    );
  }
}
