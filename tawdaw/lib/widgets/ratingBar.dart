import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class RatingBarWidget extends StatefulWidget {
  RatingBarWidget({key, this.qteStock});
  final int? qteStock;

  @override
  State<RatingBarWidget> createState() => _RatingBarWidgetState();
}

class _RatingBarWidgetState extends State<RatingBarWidget> {
  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      itemSize: 40,
      initialRating: widget.qteStock!.toDouble(),
      minRating: 1,
      direction: Axis.horizontal,
      allowHalfRating: true,
      itemCount: 1,
      itemBuilder: (context, _) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.star,
            color: Colors.amber,
          ),
          Text(
            "4.5",
            style: TextStyle(
              fontFamily: "Poppins",
              color: Colors.blueGrey,
            ),
          )
        ],
      ),
      onRatingUpdate: (rating) {
        print(rating);
      },
    );
  }
}
