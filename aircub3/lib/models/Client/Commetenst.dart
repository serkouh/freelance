import 'package:flutter/material.dart';

class FacebookComment {
  final String name;
  final String text;
  final String img;
  final int likes;

  FacebookComment({
    required this.name,
    required this.text,
    required this.img,
    required this.likes,
  });
}

class CommentWidget extends StatefulWidget {
  final FacebookComment comment;

  CommentWidget({required this.comment});

  @override
  _CommentWidgetState createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {
  bool isLiked = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(right: 8, left: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage:
                    NetworkImage(widget.comment.img), // Replace with your image
              ),
              SizedBox(width: 8.0),
              Text(
                widget.comment.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF005187),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.0),
          Text(widget.comment.text),
          SizedBox(height: 4.0),
          Row(
            children: [
              Icon(Icons.thumb_up,
                  size: 16.0, color: isLiked ? Color(0xFF005187) : Colors.grey),
              SizedBox(width: 4.0),
              Text('${widget.comment.likes} Likes'),
              SizedBox(width: 16.0),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLiked = !isLiked;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: MaterialStateProperty.all(Colors.white),
                  elevation: MaterialStateProperty.all(0),
                ),
                child: Text('Like',
                    style: TextStyle(
                        color: isLiked ? Color(0xFF005187) : Colors.grey)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
