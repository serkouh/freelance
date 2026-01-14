import 'package:aircub3/models/prestatire.dart';
import 'package:aircub3/screens/profile_prestataire.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Prestatire_card extends StatefulWidget {
  final Prestataire prestataire;

  Prestatire_card({required this.prestataire});

  @override
  _Prestatire_cardState createState() => _Prestatire_cardState();
}

class _Prestatire_cardState extends State<Prestatire_card> {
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
    return Container(
      height: 215.0,
      width: 200.0,
      margin: EdgeInsets.all(5.0),
      child: FlipCard(
        direction: FlipDirection.HORIZONTAL,
        front: _buildFront(),
        back: _buildBack(),
      ),
    );
  }

  Widget _buildFront() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 128.0,
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(10.0),
                  bottomRight: Radius.circular(10.0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      // Navigate to the seller page when the row is tapped
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProfilePrestataire(
                            userId: widget.prestataire.id,
                          ),
                        ),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          height: 30,
                          child: CircleAvatar(
                            backgroundImage:
                                NetworkImage(widget.prestataire.avatarUrl),
                          ),
                        ),
                        SizedBox(width: 5),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.3,
                              child: AutoSizeText(
                                widget.prestataire.name,
                                maxLines: 1,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF005187),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  color: Colors.yellow,
                                  size: 17,
                                ),
                                Text(
                                    ' ${widget.prestataire.rating} (${widget.prestataire.numberOfReviews} avis)'),
                              ],
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  SizedBox(height: 7.0),
                  Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        buildTextWithIcon(
                          selectedLanguage == "English"
                              ? widget.prestataire.catEN
                              : selectedLanguage == "Arabic"
                                  ? widget.prestataire.catAR
                                  : widget.prestataire.cat,
                          'assets/download-removebg-preview (80).png',
                        ),
                        SizedBox(
                          height: 3,
                        ),
                        buildTextWithIcon(
                          selectedLanguage == "English"
                              ? widget.prestataire.jobEN
                              : selectedLanguage == "Arabic"
                                  ? widget.prestataire.jobAR
                                  : widget.prestataire.job,
                          'assets/download-removebg-preview (96).png',
                        ),
                        SizedBox(
                          height: 3,
                        ),
                        buildTextWithIcon(
                          selectedLanguage == "English"
                              ? widget.prestataire.cityEN
                              : selectedLanguage == "Arabic"
                                  ? widget.prestataire.cityAR
                                  : widget.prestataire.city +
                                      ' , ' +
                                      widget.prestataire.diponiilite,
                          'assets/download-removebg-preview (97).png',
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.all(10.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: 8.0),
                    child: Icon(
                      Icons.description,
                      color: Color(0xFF005187),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.prestataire.description != 'null'
                          ? widget.prestataire.description
                          : "Pas de description",
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        // fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(
              height: 1,
              color:
                  Color(0xFF005187)), // Divider between description and address
          Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.all(10.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: 8.0),
                    child: Icon(
                      Icons.location_on,
                      color: Color(0xFF005187),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${widget.prestataire.Adress}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        //   fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTextWithIcon(String text, String icon) {
    return Row(
      children: [
        Image.asset(
          icon,
          color: Color(0xFF005187),
          fit: BoxFit.contain,
          width: 20,
          height: 20,
        ),
        SizedBox(width: 4),
        Container(
          width: MediaQuery.of(context).size.width * 0.3,
          child: AutoSizeText(
            text,
            maxLines: 1,
            style: TextStyle(
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}
