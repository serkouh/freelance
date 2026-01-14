

// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';


class SnackBar extends StatelessWidget {
   SnackBar({ required this.content});


Text content;
  

  @override
  Widget build(BuildContext context) {
    return  SnackBar(
            content:  Text('$content'),
          
            
          );
  }
}