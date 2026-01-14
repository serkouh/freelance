import 'package:aircub3/models/new_client/Demande_details_accepter.dart';
import 'package:aircub3/models/new_client/DetailsDemande.dart';
import 'package:aircub3/models/new_client/prestataire_map.dart';
import 'package:aircub3/models/new_client/service_model.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Encours_service_widget extends StatefulWidget {
  final ServiceData data;

  const Encours_service_widget({Key? key, required this.data})
      : super(key: key);

  @override
  _Encours_service_widgetState createState() => _Encours_service_widgetState();
}

class _Encours_service_widgetState extends State<Encours_service_widget> {
  late SharedPreferences _prefs;
  String adress = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';

      adress = _prefs.getString('adresse') == null
          ? ''
          : _prefs.getString('adresse').toString();
    });
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  String selectedLanguage = '';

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
  Widget build(BuildContext context) {
    return Center(
        key: ValueKey('Actuel'),
        child: Container(
          padding: EdgeInsets.all(8.0), // Add padding
          decoration: BoxDecoration(
            //  border: Border.all(color: Colors.blue, width: 2), // Add blue border
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Container(
            padding: EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                  color: Color(0xFF005187), width: 1), // Add blue border

              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.data.imgs.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                              12.0), // Specify the border radius
                          child: Image.network(
                            widget.data.imgs[index],
                            height: 100,
                            width: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 10),
                Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.title, color: Color(0xFF005187)),
                          SizedBox(width: 10),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.4,
                            child: Text(
                              widget.data.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.calendar_today,
                              size: 18, color: Color(0xFF005187)),
                          SizedBox(width: 10),
                          Text(
                            translate('Date de traitement', AllArabic,
                                    AllEnglish) +
                                " :",
                            style: TextStyle(fontSize: 12),
                          ),
                          SizedBox(width: 10),
                          Text(
                            widget.data.date +
                                " " +
                                widget.data.time.substring(0, 5),
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.timer, size: 18, color: Color(0xFF005187)),
                          SizedBox(width: 10),
                          Text(
                            translate(
                                    "Nombre d'heures", AllArabic, AllEnglish) +
                                " :",
                            style: TextStyle(fontSize: 12),
                          ),
                          SizedBox(width: 10),
                          Text(
                            widget.data.duree + " h",
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              size: 18, color: Color(0xFF005187)),
                          SizedBox(width: 10),
                          Text(
                            translate("Adresse", AllArabic, AllEnglish) + " :",
                            style: TextStyle(fontSize: 12),
                          ),
                          SizedBox(width: 10),
                          Container(
                              width: MediaQuery.of(context).size.width * 0.7,
                              child: Text(
                                widget.data.address,
                                style: TextStyle(fontSize: 12),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              )),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MapPage(widget.data.id),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map), // Add your desired icon here
                      SizedBox(width: 8), // Add spacing between icon and text
                      Text(
                        translate("Voir l'annonce", AllArabic, AllEnglish),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  style: ElevatedButton.styleFrom(
                    primary: Color(0xFF005187),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                )
                /*  SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Column(
                crossAxisAlignment: selectedLanguage == "Arabic"
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications,
                          color: Color(0xFF005187),
                        ),
                        SizedBox(width: 8),
                        Text(
                          translate('vous avez recu', AllArabic, AllEnglish) +
                              ' ${widget.data.offers.length} ' +
                              translate('offres', AllArabic, AllEnglish),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF005187),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 50,
                    child: ListView.builder(
                      reverse: selectedLanguage == "Arabic",
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.data.offers.length,
                      itemBuilder: (context, index) {
                        return CircleAvatar(
                          radius: 25,
                          backgroundImage: NetworkImage(
                            widget.data.offers[index].image,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),*/
              ],
            ),
          ),
        ));
  }
}
