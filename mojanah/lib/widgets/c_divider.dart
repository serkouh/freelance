import 'package:flutter/material.dart';

class CDivider extends StatelessWidget {
  const CDivider(
      {super.key, double? marginY, double? marginX, double? paddingX})
      : marginY = marginY ?? 0,
        marginX = marginX ?? 0,
        paddingX = paddingX ?? 16;

  final double marginY;
  final double marginX;
  final double paddingX;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: paddingX),
      margin: EdgeInsets.symmetric(vertical: marginY, horizontal: marginX),
      child: Divider(
        height: 0,
        thickness: 1,
        color: Colors.grey.shade200,
      ),
    );
  }
}
