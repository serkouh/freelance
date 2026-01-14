import 'package:aircub3/models/prestatire.dart';
import 'package:aircub3/screens/profile_prestataire.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Prestatire_card_map extends StatefulWidget {
  final Prestataire prestataire;

  Prestatire_card_map({required this.prestataire});

  @override
  _Prestatire_card_mapState createState() => _Prestatire_card_mapState();
}

class _Prestatire_card_mapState extends State<Prestatire_card_map> {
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
    print(widget.prestataire.rating);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100.0,
      width: 200.0,
      margin: EdgeInsets.all(5.0),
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
                height: 75.0,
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
                                    )),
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
                            SizedBox(width: 8.0),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.3,
                                    child: AutoSizeText(
                                      widget.prestataire.name,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontWeight: FontWeight
                                            .bold, // Make the text bold
                                        color: Color(0xFF005187),
                                      ),
                                    )),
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
                      SizedBox(height: 9),
                      buildTextWithIcon(
                          translate(widget.prestataire.diponiilite + " Dh",
                              AllArabic, AllEnglish),
                          'assets/download-removebg-preview (98).png'),
                    ])),
          ],
        ),
      ),
    );
  }

  Widget buildTextWithIcon(String text, String icon) {
    return Row(
      children: [
        Image.asset(
          icon,
          //  color: Color(0xFF005187),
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
            )),
      ],
    );
  }
}
