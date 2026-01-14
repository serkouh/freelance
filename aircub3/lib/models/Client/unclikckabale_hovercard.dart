import 'package:aircub3/models/Client/categories.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/*
class Unclickabale_HoverCard extends StatefulWidget {
  final Category cardData;

  Unclickabale_HoverCard({required this.cardData});

  @override
  _Unclickabale_HoverCardState createState() => _Unclickabale_HoverCardState();
}

class _Unclickabale_HoverCardState extends State<Unclickabale_HoverCard> {
  bool _isHovered = false;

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
        borderRadius: BorderRadius.circular(15.0),
      ),
      child: Stack(
        children: [
          // Background Image
          ClipRRect(
            borderRadius: BorderRadius.circular(15.0),
            child: Image.network(
              widget.cardData.img,
              height: 1000.0 * baseSize,
              width: 1510.0 * baseSize,
              fit: BoxFit.cover,
            ),
          ),
          // Light Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15.0),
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
                  widget.cardData.label,
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
*/
class Unclickable_HoverCard extends StatefulWidget {
  final Category cardData;
  final bool isSelected;

  Unclickable_HoverCard({
    required this.cardData,
    required this.isSelected,
  });

  @override
  _Unclickable_HoverCardState createState() => _Unclickable_HoverCardState();
}

class _Unclickable_HoverCardState extends State<Unclickable_HoverCard> {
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
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    final baseSize = widget.isSelected ? 0.9 : 1.0; // 10% smaller on hover
    print(widget.isSelected);
    return Card(
        elevation: widget.isSelected ? 12.0 : 6.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(widget.isSelected ? 25 : 15),
        ),
        child: Stack(
          children: [
            // Background Image
            ClipRRect(
              borderRadius: BorderRadius.circular(widget.isSelected ? 25 : 15),
              child: Image.network(
                widget.cardData.img,
                height: 1000.0 * baseSize,
                width: 1510.0 * baseSize,
                fit: BoxFit.cover,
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
                        ? widget.cardData.labelEN
                        : selectedLanguage == "Arabic"
                            ? widget.cardData.labelAR
                            : widget.cardData.label,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}
