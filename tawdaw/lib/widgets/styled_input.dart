import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:form_validator/form_validator.dart';
import 'package:get/get.dart';

import '../utils/size.dart';

class StyledFieldInput extends StatefulWidget {
  const StyledFieldInput({
    key,
    required this.label,
    required this.controller,
    this.hintText,
    this.padding,
    this.prefixIcon,
    this.suffixIcon,
    this.inputBackground,
    this.height,
    this.labelHeight,
  });
  final String label;
  final String? hintText;
  final EdgeInsetsGeometry? padding;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? inputBackground;
  final double? height;
  final double? labelHeight;
  final TextEditingController controller;

  @override
  State<StyledFieldInput> createState() => _StyledFieldInputState();
}

class _StyledFieldInputState extends State<StyledFieldInput> {
  @override
  Widget build(BuildContext context) {
    var bigSize = widget.label == "Job Details"
        ? "Job Details"
        : widget.label == "Requirements"
            ? "Requirements"
            : widget.label == "Details"
                ? "Details"
                : "Details";

    ValidationBuilder.setLocale("nl");
    return Container(
      margin: const EdgeInsets.only(
        left: 10,
      ),
      child: Column(
        children: [
          Container(
              alignment: Alignment.topLeft,
              child: Text(
                "${widget.label}",
                style: Theme.of(context).textTheme.bodyText1,
              )),
          widget.label == bigSize
              ? Container(
                  alignment: Alignment.topLeft,
                  child: Text(
                    "Tell us all about your problem so our team can help you in the best way possible.",
                    style: Theme.of(context).textTheme.bodyText2,
                  ))
              : Container(),
          Container(
              margin: const EdgeInsets.only(top: 10, right: 30),
              //padding: const EdgeInsets.only(left: 30, right: 30),
              height: widget.label == bigSize ? widget.height : null,
              alignment: widget.label == bigSize
                  ? Alignment.topLeft
                  : Alignment.center,
              decoration: BoxDecoration(
                color: widget.inputBackground,
                borderRadius: BorderRadius.all(
                    Radius.circular(widget.label == bigSize ? 10 : 20)),
              ),
              child: TextFormField(
                enabled:
                    (widget.label == "City" || widget.label == "KVK Number")
                        ? false
                        : true,
                maxLength: widget.label == bigSize ? 2000 : null,
                style: TextStyle(
                    fontFamily: "Poppins",
                    color: const Color.fromARGB(255, 29, 29, 29),
                    fontSize: 15,
                    height: widget.label == bigSize ? null : 1.0,
                    fontWeight: FontWeight.w500),
                controller: widget.controller,
                maxLines: widget.label == bigSize ? 6 : 1,
                keyboardType: (widget.label == "Téléphone" ||
                        widget.label == "Code postal" ||
                        widget.label == "Code")
                    ? TextInputType.number
                    : widget.label == "Email"
                        ? TextInputType.emailAddress
                        : (widget.label == "Password" ||
                                widget.label == "Repeat Password")
                            ? TextInputType.visiblePassword
                            : widget.label == bigSize
                                ? TextInputType.multiline
                                : TextInputType.text,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                          Radius.circular(widget.label == bigSize ? 10 : 20)),
                      borderSide: const BorderSide(color: Colors.red)),
                  errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                          Radius.circular(widget.label == bigSize ? 10 : 20)),
                      borderSide: const BorderSide(color: Colors.red)),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                          Radius.circular(widget.label == bigSize ? 10 : 20)),
                      borderSide: BorderSide(width: width)),
                  suffixIcon: widget.suffixIcon != null
                      ? GestureDetector(
                          child: const Icon(Icons.visibility_off_rounded),
                          onTap: () {},
                        )
                      : null,
                  hintText: widget.label,
                  hintStyle: TextStyle(
                      fontFamily: "Poppins",
                      color: const Color.fromARGB(255, 179, 177, 180),
                      fontSize: 12.0,
                      fontWeight: FontWeight.w300),
                ),
                validator: widget.label == "Email"
                    ? ValidationBuilder()
                        .email()
                        .minLength(10)
                        .maxLength(50)
                        .build()
                    : widget.label == "Password"
                        ? ValidationBuilder().minLength(8).maxLength(25).build()
                        : ValidationBuilder()
                            .minLength(2)
                            .maxLength(25)
                            .build(),
                onChanged: (value) {},
              )),
        ],
      ),
    );
  }
}
