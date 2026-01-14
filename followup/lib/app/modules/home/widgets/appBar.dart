import 'package:flutter/material.dart';
import 'package:followup/utils/assets.dart';

class AppBarWidget extends StatelessWidget {
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.asset(
                logo_back,
                height: 60,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
