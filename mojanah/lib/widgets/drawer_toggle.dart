import 'package:flutter/material.dart';
import 'package:mojanah/theme/app_colors.dart';

class DrawerToggle extends StatelessWidget {
  const DrawerToggle({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      left: 16,
      child: Builder(
        builder: (BuildContext context) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.primaryGreenDark,
              borderRadius: BorderRadius.circular(999),
            ),
            child: IconButton(
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              icon: const Icon(
                Icons.menu,
                color: Colors.white,
                size: 24.0,
              ),
            ),
          );
        },
      ),
    );
  }
}
