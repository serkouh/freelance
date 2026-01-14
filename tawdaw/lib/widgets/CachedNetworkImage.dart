import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';

import '../utils/assets.dart';

// ignore: must_be_immutable
class CachedNetImage extends StatelessWidget {
  CachedNetImage(
      {key,
      this.url,
      this.height,
      this.width,
      this.boxShadow,
      this.borderRadius,
      this.fit});

  String? url;
  double? height;
  double? width;
  BoxShadow? boxShadow;
  BorderRadiusGeometry? borderRadius;
  BoxFit? fit;
  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url.toString(),
      imageBuilder: (context, imageProvider) => Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            boxShadow ??
                BoxShadow(
                  color: Colors.white,
                ), //BoxShadow
          ],
          borderRadius: borderRadius,
          image: DecorationImage(
            image: imageProvider,
            fit: fit,
          ),
        ),
      ),
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) => Image.asset(
        KProductImagePlaceHolder,
        width: 90,
      ),
    );
  }
}
