import 'package:flutter/material.dart';

class PopAppBar extends StatelessWidget implements PreferredSizeWidget {
  PopAppBar({super.key, required this.title, Color? color})
      : color = color ?? Colors.green.shade50;

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: color,
      scrolledUnderElevation: 0.2,
      shadowColor: Colors.green.shade50,
      elevation: 0,
      title: Text(title),
      // back button
      leading: Container(
        margin: const EdgeInsets.all(5),
        child: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
          color: Colors.black,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
