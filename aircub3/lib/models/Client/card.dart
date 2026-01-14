import 'package:aircub3/models/Client/categories.dart';
import 'package:aircub3/models/new_client/list_services.dart';
import 'package:aircub3/screens/all_services.dart';
import 'package:aircub3/screens/categories.dart';
import 'package:aircub3/screens/service_wtih)sub.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HoverCard extends StatefulWidget {
  final Category cardData;

  HoverCard({required this.cardData});

  @override
  _HoverCardState createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _isHovered = false;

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

  void _updateHoverState(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
    });
  }

  @override
  Widget build(BuildContext context) {
    final baseSize = _isHovered ? 1.05 : 1.0; // 5% bigger on hover

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => service_with_cat(
                    type: widget.cardData.label,
                    id: widget.cardData.id,
                  )),
        );
        /*  Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ListBigServices()),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => List_Serive_Provider()),
        );*/
      },
      child: MouseRegion(
        onEnter: (_) => _updateHoverState(true),
        onExit: (_) => _updateHoverState(false),
        child: Card(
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
                    Container(
                      width: MediaQuery.of(context).size.width * 0.4 - 20,
                      child: AutoSizeText(
                        selectedLanguage == "English"
                            ? widget.cardData.labelEN
                            : selectedLanguage == "Arabic"
                                ? widget.cardData.labelAR
                                : widget.cardData.label,
                        maxLines: 2,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    /*SizedBox(height: 8.0),
                    Text(
                      widget.cardData.text,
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
        ),
      ),
    );
  }
}
