import 'dart:math';
import 'package:aircub3/models/Client/city.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class unckliabale_city extends StatefulWidget {
  final City city;
  final bool isSelected;

  unckliabale_city({
    required this.city,
    required this.isSelected,
  });

  @override
  _unckliabale_cityState createState() => _unckliabale_cityState();
}

class _unckliabale_cityState extends State<unckliabale_city> {
  bool _isHovered = false;
  late Color _randomColor;
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      ;
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> Eglish) {
    if (selectedLanguage == "English") {
      return Eglish[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    _randomColor = _getRandomColor();
  }

  Color _getRandomColor() {
    Random random = Random();
    return Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
  }

  void _updateHoverState(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
    });
  }

  @override
  Widget build(BuildContext context) {
    final baseSize = _isHovered ? 1.05 : 1.0; // 5% bigger on hover

    return Card(
      elevation: _isHovered ? 12.0 : 6.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(widget.isSelected ? 25 : 15),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(widget.isSelected ? 25 : 15),
            child: Image.network(
              widget.city.imageUrl,
              height: 1000.0 * baseSize,
              width: 1510.0 * baseSize,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.isSelected ? 25 : 15),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Color(0xFF005187).withOpacity(0.8),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Light Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(widget.isSelected ? 25 : 15),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: widget.isSelected
                      ? [
                          Color.fromARGB(255, 0, 49, 81).withOpacity(1),
                          Colors.transparent,
                        ]
                      : [
                          Color(0xFF005187).withOpacity(0.8),
                          Colors.transparent,
                        ],
                ),
              ),
            ),
          ),
          // Text
          Positioned(
            bottom: 16.0,
            left: 10.0,
            right: 10.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedLanguage == "English"
                      ? widget.city.nameEN
                      : selectedLanguage == "Arabic"
                          ? widget.city.nameAR
                          : widget.city.name,
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.0),
                /* Text(
                    'ID: ${widget.city.id}',
                    style: TextStyle(
                      fontSize: 12.0,
                      color: Colors.white,
                    ),
                  ),*/
              ],
            ),
          ),
        ],
      ),
    );
  }
}
