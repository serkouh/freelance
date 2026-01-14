import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:form_validator/form_validator.dart';
import 'package:get/get.dart';

import '../../../utils/size.dart';
import '../controller/auth_controller.dart';

class CustomAuthInput extends GetView<AuthController> {
  CustomAuthInput(
      {key,
      required this.label,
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
      this.redOnly,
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
  final bool? redOnly;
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
          Container(
              //padding: const EdgeInsets.only(left: 30, right: 30),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: inputBackground,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              child: TextFormField(
                //             onEditingComplete: () {
                //   // Your state update logic here

                // },
                readOnly: redOnly ?? false,
                obscureText:
                    suffixIcon != null ? controller.hidePassword.value : false,
                enabled: (label == "Email") ? false : true,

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
                  fillColor: Theme.of(context).backgroundColor,
                  focusedBorder: OutlineInputBorder(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(10.0)),
                      borderSide: BorderSide(
                        color: Theme.of(context).textTheme.headline1!.color!,
                      )),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide:
                          BorderSide(width: 0, color: Colors.transparent)),
                  errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: const BorderSide(color: Colors.red)),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      borderSide: BorderSide(
                        width: 0,
                        color: Theme.of(context).textTheme.headline1!.color!,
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
