import 'package:flutter/material.dart';

import '../../../utils/assets.dart';
import '../../../widgets/spaces.dart';

class PopUpMenu extends StatefulWidget {
  PopUpMenu({key, required this.selectedMenu});

  String selectedMenu;
  @override
  State<PopUpMenu> createState() => _PopUpMenuState();
}

class _PopUpMenuState extends State<PopUpMenu> {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Image.asset(
        "$Ksetting",
        width: 29,
        color: Theme.of(context).iconTheme.color,
      ),
      onSelected: (value) {
        setState(() {
          widget.selectedMenu = value;
          print(widget.selectedMenu);
        });
      },
      itemBuilder: (BuildContext context) {
        return {'Latest', 'Biggest', 'Oldest'}
            .map((String choice) => PopupMenuItem<String>(
                  value: choice,
                  child: Row(
                    children: [
                      choice == widget.selectedMenu
                          ? const Icon(
                              Icons.check,
                              size: 15,
                            )
                          : Container(),
                      kSpaceHor10,
                      Text(
                        choice,
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).iconTheme.color,
                          fontSize: 15.0,
                        ),
                      ),
                    ],
                  ),
                ))
            .toList();
      },
    );
  }
}
