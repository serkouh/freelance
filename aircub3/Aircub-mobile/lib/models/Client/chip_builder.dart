import 'package:flutter/material.dart';

class ChipListBuilder extends StatelessWidget {
  final List<String> chipList;

  ChipListBuilder({required this.chipList});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemCount: chipList.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(4.0),
          child: Chip(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                    topRight: Radius.circular(5),
                    bottomLeft: Radius.circular(5),
                    topLeft: Radius.circular(5),
                    bottomRight: Radius.circular(5))),
            label: Text(chipList[index]),
            avatar: CircleAvatar(
              backgroundColor:
                  Color(0xFF6FA1D2), // Lighter version of the color
              child: Icon(
                Icons.check,
                color: Colors.white,
              ),
            ),
            backgroundColor: Color(0xFF005187),
            labelStyle: TextStyle(color: Colors.white),
          ),
        );
      },
    );
  }
}
