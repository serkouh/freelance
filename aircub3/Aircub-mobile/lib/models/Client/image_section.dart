import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

class SectionItem extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final String selectedLanguage;

  SectionItem(
      this.title, this.description, this.imagePath, this.selectedLanguage);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200.0,
      margin: EdgeInsets.only(right: 16.0, bottom: 5, top: 5, left: 5),
      padding: EdgeInsets.only(right: 5.0, left: 5, top: 10, bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: selectedLanguage == "Arabic"
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          /*  Container(
            decoration: BoxDecoration(
              color: Color(0xFF005187),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.0),
                topRight: Radius.circular(12.0),
              ),
            ),
            child: */
          Center(
            child: Image.asset(
              imagePath,
              height: 40.0,
              width: 40.0,
              fit: BoxFit.cover,
              color: Color(0xFF005187),
            ),
          ),
          SizedBox(height: 8.0),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: AutoSizeText(
              title,
              maxLines: 1,
              style: TextStyle(
                color: Color(0xFF005187),
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8.0),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              description,
              style: TextStyle(
                color: Colors.black,
                fontSize: 14.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
