import 'package:aircub3/models/new_client/service_model.dart';
import 'package:aircub3/screens/chat_details.dart';
import 'package:aircub3/screens/checkout.dart';
import 'package:aircub3/screens/profile_prestataire.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../Client/service_ready.dart';

class OfferItem extends StatefulWidget {
  final Offer offer;
  final String image;
  final String titre;
  final String date;
  final String heur;
  final String nbr;
  final String cityAR;
  final String cityEN;
  final String city;
  final String specAR;
  final String specEN;
  final String spec;

  const OfferItem({
    Key? key,
    required this.offer,
    required this.image,
    required this.titre,
    required this.date,
    required this.heur,
    required this.nbr,
    required this.cityAR,
    required this.cityEN,
    required this.city,
    required this.specAR,
    required this.specEN,
    required this.spec,
  }) : super(key: key);

  @override
  _OfferItemState createState() => _OfferItemState();
}

class _OfferItemState extends State<OfferItem> {
  late SharedPreferences _prefs;
  late String selectedLanguage;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'French';
    });
  }

  Future<void> _saveLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });
    await _prefs.setString('selectedLanguage', language);
  }

  String translate(
      String key, Map<String, String> Arabic, Map<String, String> English) {
    if (selectedLanguage == "English") {
      return English[key] ?? key;
    } else if (selectedLanguage == "Arabic") {
      return Arabic[key] ?? key;
    } else {
      return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3), // changes position of shadow
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
              onTap: () {
                // Navigate to the seller page when the row is tapped
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ProfilePrestataire(
                            userId: widget.offer.idPrestataire.toString(),
                          )),
                );
              },
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(widget.offer.image),
                      radius: 22,
                    ),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width - 110,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Text(
                                '${widget.offer.firstName} ${widget.offer.lastName}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                '${widget.offer.prix} Dh ',
                                style: TextStyle(
                                  color: Color(0xFF005187),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "${selectedLanguage == "English" ? widget.cityEN : selectedLanguage == "Arabic" ? widget.cityAR : widget.city} , ${selectedLanguage == "English" ? widget.specEN : selectedLanguage == "Arabic" ? widget.specAR : widget.spec}",
                          style: TextStyle(
                            // fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    )
                  ])),
          SizedBox(height: 8),
          Container(
            width: MediaQuery.of(context).size.width - 60,
            child: Text(
              widget.offer.description.toString(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontStyle: FontStyle.italic,
                fontSize: 14,
                color: Colors.grey[900],
              ),
            ),
          ),
          /*  Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: widget.offer.inclus.map((advantage) {
              return Chip(
                avatar: Icon(Icons.code, size: 16, color: Colors.black),
                label: Text(
                  advantage,
                  style: TextStyle(color: Colors.black),
                ),
                backgroundColor: Colors.grey[300],
                elevation: 0,
              );
            }).toList(),
          ),
           Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
               /* Row(
                  children: [
                    Icon(Icons.work, size: 14, color: Colors.black),
                    SizedBox(width: 5),
                    Text(
                      widget.offer.experience,
                      style: TextStyle(fontSize: 12, color: Colors.black),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Row(
                  children: [
                    Icon(Icons.build, size: 14, color: Colors.black),
                    SizedBox(width: 5),
                    Text(
                      widget.offer.tools,
                      style: TextStyle(fontSize: 12, color: Colors.black),
                    ),
                  ],
                ),
                SizedBox(height: 5),*/
               
              ],
            ),
          ),*/
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatPage(
                        id: widget.offer.idPrestataire.toString(),
                        sender: widget.offer.firstName +
                            " " +
                            widget.offer.lastName,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                ),
                icon: Icon(Icons.message),
                label: Text(
                  translate('Envoyer un message', AllArabic, AllEnglish),
                  style: TextStyle(fontSize: 14),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => CheckoutPage(
                            unit: widget.heur,
                            date: widget.date,
                            nbr: double.parse(
                                widget.nbr), // Static demo number of hours
                            desc: widget
                                .offer.description, // Static demo description
                            Price: widget.offer.prix, // Static demo price
                            product: ServiceReady(
                              productName: widget.titre,
                              productPrice: 50.0,
                              quantity: double.parse(widget.nbr),
                              mainImage: widget.image,
                              subImages: ['sub_image1.jpg', 'sub_image2.jpg'],
                              rating: widget.offer.comission,
                              reviewCount: widget.offer.idPrestataire,
                              id: widget.offer.idPrestation,
                            ))),
                  );
                },
                style: ElevatedButton.styleFrom(
                  primary: Colors.green[900],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                ),
                icon: Icon(Icons.check_circle),
                label: Text(
                  translate('Choisir', AllArabic, AllEnglish),
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
/**/