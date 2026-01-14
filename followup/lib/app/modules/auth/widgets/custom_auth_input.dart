import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:followup/app/modules/auth/controllers/auth_controller.dart';
import 'package:followup/utils/size.dart';
import 'package:followup/widgets/spaces.dart';

class CustomAuthInput extends GetView<AuthController> {
  CustomAuthInput(
      {required this.label,
      required this.textEditingController,
      this.hintText,
      this.labelColor,
      this.padding,
      this.prefixIcon,
      this.suffixIcon,
      this.inputBackground,
      this.height,
      this.labelHeight,
      this.validator,
      this.redOnly = true,
      this.keyboardType});
  final String label;
  final Color? labelColor;
  final String? hintText;
  final EdgeInsetsGeometry? padding;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? inputBackground;
  final double? height;
  final double? labelHeight;
  bool redOnly = true;
  final TextInputType? keyboardType;
  final TextEditingController textEditingController;
  FormFieldValidator<String>? validator;
  @override
  Widget build(BuildContext context) {
    final focusNode = FocusNode();
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 20,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              width: width,
              child: Text(
                "${label}".tr,
                style: TextStyle(
                    fontFamily: "Poppins",
                    fontSize: labelHeight ?? 15.0,
                    color: Theme.of(context).iconTheme.color,
                    fontWeight: FontWeight.w500),
              )),
          kSpaceHor10,
          Container(
              //padding: const EdgeInsets.only(left: 30, right: 30),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: inputBackground,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              child: TextFormField(
                obscureText:
                    suffixIcon != null ? controller.hidePassword.value : false,

                style: TextStyle(
                    fontFamily: "Poppins",
                    color: Theme.of(context).iconTheme.color,
                    fontSize: 15,
                    height: 1.0,
                    fontWeight: FontWeight.w500),
                controller: textEditingController,
                maxLines: 1, autocorrect: true,
                keyboardType: keyboardType ?? TextInputType.text,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Color.fromARGB(255, 248, 243, 226),
                  focusedBorder: OutlineInputBorder(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(10.0)),
                      borderSide: BorderSide(
                        color: Color.fromARGB(255, 174, 171, 171),
                      )),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide:
                          BorderSide(width: 0, color: Colors.transparent)),
                  errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: const BorderSide(color: Colors.red)),
                  enabled: redOnly,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(
                        width: 0,
                        color: const Color.fromARGB(255, 182, 181, 181),
                      )),
                  suffixIcon: suffixIcon != null ? suffixIcon : null,
                  hintText: hintText != null ? hintText : label,
                  hintStyle: TextStyle(
                      fontFamily: "Poppins",
                      fontWeight: FontWeight.w400,
                      color: const Color.fromARGB(255, 155, 155, 154),
                      fontSize: 12),
                ),

                // prefixIcon: prefixIcon,

                validator: validator,
                // onChanged: (value) {},
              )),
        ],
      ),
    );
  }
}
