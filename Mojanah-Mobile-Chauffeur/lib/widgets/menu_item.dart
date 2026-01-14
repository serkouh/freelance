import 'package:flutter/material.dart';

class MenuItem extends StatelessWidget {
  const MenuItem({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: () {
        if (onTap != null) {
          onTap!();
        }
      },
      padding: const EdgeInsets.all(0),
      child: ListTile(
        leading: Icon(
          icon,
          size: 28,
          color: Colors.grey.shade700,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 18,
          color: Colors.grey.shade700,
        ),
      ),
    );
  }

  static Widget divider() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 0,
        thickness: 1,
        color: Colors.grey.shade200,
      ),
    );
  }
}
