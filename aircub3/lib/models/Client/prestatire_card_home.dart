import 'package:aircub3/models/prestatire.dart';
import 'package:aircub3/screens/profile_prestataire.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class prestatire_card_home extends StatefulWidget {
  final Prestataire prestataire;

  prestatire_card_home({required this.prestataire});

  @override
  _prestatire_card_homeState createState() => _prestatire_card_homeState();
}

class _prestatire_card_homeState extends State<prestatire_card_home> {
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
    return GestureDetector(
        onTap: (() {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ProfilePrestataire(
                      userId: widget.prestataire.id,
                    )),
          );
        }),
        child: Container(
          height: 160.0,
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
                  height: 160.0,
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
                      SizedBox(
                        height: 5,
                      ),
                      Row(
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
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              AutoSizeText(
                                widget.prestataire.name,
                                maxLines: 1,
                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.bold, // Make the text bold
                                  color: Color(0xFF005187),
                                ),
                              ),
                              Row(
                                children: [
                                  /*  Icon(
                                    Icons.location_on,
                                    size: 15,
                                    color: Color(0xFF005187),
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),*/
                                  Text(
                                    selectedLanguage == "English"
                                        ? widget.prestataire.cityEN
                                        : selectedLanguage == "Arabic"
                                            ? widget.prestataire.cityAR
                                            : widget.prestataire.city,
                                    style: TextStyle(
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              /*  Container(
                                height: 20,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                   
                                    Row(
                                      children: [
                                        Text(' | ${widget.prestataire.rating}'),
                                        Icon(
                                          Icons.star,
                                          color: Colors.yellow,
                                          size: 17,
                                        ),
                                      ],
                                    ),
                                    Text(''),
                                  ],
                                )),*/
                            ],
                          )
                        ],
                      ),
                      SizedBox(
                        height: 3,
                      ),
                      /*Divider(
                        thickness: 1,
                        color: Color(0xFF005187),
                      ),
                      Container(
                        height: 30,
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.0), // Add left and right paddings
                        alignment: Alignment
                            .center, // Center the child within the container
                        child: AutoSizeText(
                          widget.prestataire.title,
                          maxLines: 2,
                          textAlign: TextAlign
                              .center, // Center the text within the AutoSizeText widget
                          style: TextStyle(
                            // fontWeight: FontWeight.bold, // Make the text bold
                            color: Colors.black,
                          ),
                        ),
                      ),*/
                      Center(
                          child: Container(
                        // width: 150,
                        child: Divider(
                          thickness: 1,
                          color: Color(0xFF005187),
                        ),
                      )),
                      Padding(
                          padding: EdgeInsets.only(
                              left: 8.0), // Add padding only to the left side
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              buildTextWithIcon(
                                  selectedLanguage == "English"
                                      ? widget.prestataire.catEN
                                      : selectedLanguage == "Arabic"
                                          ? widget.prestataire.catAR
                                          : widget.prestataire.cat,
                                  'assets/download-removebg-preview (80).png'),
                              SizedBox(
                                height: 7,
                              ),
                              buildTextWithIcon(
                                  selectedLanguage == "English"
                                      ? widget.prestataire.jobEN
                                      : selectedLanguage == "Arabic"
                                          ? widget.prestataire.jobAR
                                          : widget.prestataire.job,
                                  'assets/download-removebg-preview (96).png'),
                              SizedBox(
                                height: 7,
                              ),
                              buildTextWithIcon(widget.prestataire.diponiilite,
                                  "assets/availability-clock-icon-vector-36664753-removebg-preview (1).png"),
                            ],
                          )),
                      /* Divider(
                        thickness: 1,
                        color: Color(0xFF005187),
                      ),
                      Container(
                          height: 17,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              /*   Text('${widget.prestataire.isAvailable}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF005187),
                              )),*/
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            ProfilePrestataire(
                                              userId: widget.prestataire.id,
                                            )),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  primary: Theme.of(context)
                                      .primaryColor, // Change text color
                                  padding:
                                      EdgeInsets.zero, // Set padding to zeroa
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Add some space between icon and text
                                    Text(
                                      translate(
                                          'voir plus ', AllArabic, AllEnglish),
                                      style: TextStyle(
                                        color: Color(0xFF005187),
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.info, // Add your desired icon
                                      size: 16,
                                      color:
                                          Color(0xFF005187), // Set icon color
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )),*/
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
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
        Text(
          text,
          style: TextStyle(
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
