// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/spaces.dart';

class CustomDropDown extends StatefulWidget {
  CustomDropDown(
      {this.height,
      this.hint = "Select Category",
      required this.dropDownItem,
      required this.label,
      this.labelHeight,
      this.labelColor,
      this.isWeb = false,
      required this.controller,
      key});

  String? hint;
  final List<String> dropDownItem;
  final double? height;
  final double? labelHeight;
  final String label;
  final Color? labelColor;
  final bool? isWeb;
  TextEditingController controller;

  @override
  State<CustomDropDown> createState() => _CustomDropDownState();
}

class _CustomDropDownState extends State<CustomDropDown> {
  late List<String> _items = widget.dropDownItem; // Option 2

  String? selectedItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          left: widget.isWeb! ? 0 : 0, bottom: widget.isWeb! ? 0 : 10),
      child: Column(
        children: [
          Container(
              alignment: Alignment.centerLeft,
              child: Text(
                "${widget.label}*",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: widget.labelHeight ?? 15.0,
                  fontWeight: FontWeight.w500,
                  color: widget.labelColor,
                ),
              )),
          widget.isWeb == true ? kSpaceVert5 : kSpaceVert20,
          Container(
            // margin: EdgeInsets.only(left: 35),
            padding: const EdgeInsets.only(left: 10),

            height: widget.height ?? 50,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: const Color.fromARGB(255, 179, 177, 180),
              ),
              borderRadius: const BorderRadius.all(Radius.circular(50)),
            ),

            child: DropdownButton<String>(
              isExpanded: true,
              focusColor: const Color.fromARGB(255, 17, 17, 17),
              underline: const SizedBox(),
              dropdownColor: const Color.fromARGB(255, 255, 255, 255),
              style: const TextStyle(
                color: Color.fromARGB(255, 10, 10, 10),
              ),
              hint: Text(
                widget.hint.toString(),
                maxLines: 1,
                style: TextStyle(
                  fontFamily: "Poppins",
                  color: const Color.fromARGB(255, 26, 25, 25),
                ),
              ),
              value: selectedItem,
              onChanged: (val) async {
                setState(() {
                  selectedItem = val;
                  widget.controller.text = selectedItem!;
                });
              },
              items: _items.map((String items) {
                return DropdownMenuItem(
                  value: items,
                  child: Text(
                    "$items",
                    textAlign: TextAlign.start,
                    style: TextStyle(
                        fontFamily: "Poppins",
                        color: const Color.fromARGB(255, 44, 44, 44),
                        fontSize: widget.isWeb == true ? 13 : 15,
                        //  fontSize: 15,
                        fontWeight: FontWeight.w400),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
