import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tawdaw/screens/buyer/Languages/controller/languages_controller.dart';

import '../../../../utils/colors.dart';
import '../../../../widgets/spaces.dart';

// ignore: must_be_immutable
class MsgInputWidget extends StatelessWidget {
  TextEditingController controllerMsg = TextEditingController();
  final LanguageController languageController = Get.find();

  MsgInputWidget({
    key,
    required this.writtenMessage,
    this.onSuffixClick,
  });
  final ValueChanged<String> writtenMessage;

  Function? onSuffixClick;
  @override
  Widget build(BuildContext context) {
    clicked() {
      if (controllerMsg.text.isBlank == true) {
        controllerMsg.clear();
      }
      if (controllerMsg.text.isNotEmpty) {
        onSuffixClick!();

        controllerMsg.clear();
      }
    }

    return Container(
      alignment: Alignment.center,
      height: 90,
      decoration: BoxDecoration(
          color: MyColors.darkPink,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20), topRight: Radius.circular(20))),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Container(
              margin: const EdgeInsets.only(left: 10),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 255, 255, 255),
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              width: 50,
              child: Row(
                children: [
                  Expanded(
                    child: IconButton(
                      onPressed: clicked,
                      icon: Icon(
                        Icons.add,
                        color: MyColors.magenta,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Container(
              margin: const EdgeInsets.only(left: 10),
              alignment: Alignment.center,
              height: 50,
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 255, 255, 255),
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              child: TextFormField(
                controller: controllerMsg,
                onChanged: ((value) {
                  writtenMessage(value);
                }),
                decoration: InputDecoration(
                  hintText: "message".tr,
                  hintStyle: TextStyle(
                    fontFamily: "Poppins",
                    fontWeight: FontWeight.w400,
                    color: const Color.fromARGB(255, 155, 155, 154),
                  ),
                  // prefixIcon: prefixIcon,
                  enabledBorder:
                      const OutlineInputBorder(borderSide: BorderSide.none),
                  focusedBorder:
                      const OutlineInputBorder(borderSide: BorderSide.none),
                ),
              ),
            ),
          ),
          kSpaceHor10,
          Expanded(
            flex: 1,
            child: Container(
              margin: const EdgeInsets.only(
                right: 10,
              ),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 255, 255, 255),
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              width: 50,
              child: Row(
                children: [
                  Expanded(
                    child: IconButton(
                      onPressed: clicked,
                      icon: Icon(
                        Icons.send,
                        color: MyColors.magenta,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
