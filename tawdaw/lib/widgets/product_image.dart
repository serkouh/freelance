import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:tawdaw/utils/size.dart';
import 'package:tawdaw/widgets/CachedNetworkImage.dart';

class SaledProductImage extends StatelessWidget {
  SaledProductImage({
    key,
    required this.productImage,
  });
  String? productImage;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 10),
      child: CachedNetImage(
        url: "$productImage",
        height: 90,
        width: 90,
        borderRadius: BorderRadius.circular(50),
      ),
    );
  }
}
