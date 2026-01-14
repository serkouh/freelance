import 'package:aircub3/models/new_client/offers_UI.dart';
import 'package:aircub3/models/new_client/service_model.dart';
import 'package:aircub3/screens/chat_details.dart';
import 'package:aircub3/screens/drawer.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../screens/checkout.dart';
import '../Client/service_ready.dart';
import '../Client/services.dart';

class ServicePageNumber2 extends StatefulWidget {
  final ServiceData data;

  const ServicePageNumber2({Key? key, required this.data}) : super(key: key);
  @override
  _ServicePageNumber2State createState() => _ServicePageNumber2State();
}

class _ServicePageNumber2State extends State<ServicePageNumber2> {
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

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      drawer: CustomDrawer(currentPage: -1),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              height: 150,
              width: MediaQuery.of(context).size.width,
              child: Stack(
                children: [
                  Container(
                    height: 150,
                    width: double.infinity,
                    child: Image.network(
                      widget.data.imgs.isNotEmpty
                          ? widget.data.imgs[0]
                          : 'https://assets-global.website-files.com/6009ec8cda7f305645c9d91b/601082646d6bf4446451b0a4_6002086f72b72717ae01d954_google-doc-error-message.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    child: IconButton(
                      icon: Icon(Icons.menu),
                      onPressed: () {
                        _scaffoldKey.currentState?.openDrawer();
                      },
                    ),
                  ),
                ],
              )),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.data.title,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF005187)),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: Colors.grey,
                      size: 18,
                    ),
                    SizedBox(width: 2),
                    Text(
                      translate(widget.data.city, AllArabic, AllEnglish),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 25, // Adjust size as needed
                          height: 25, // Adjust size as needed
                          decoration: BoxDecoration(
                            color: Color(0xFF005187),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          widget.data.date +
                              " - " +
                              widget.data.time.substring(0, 5),
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 25,
                          height: 25,
                          decoration: BoxDecoration(
                            color: Color(0xFF005187),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.timer,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          widget.data.duree + ' h de service',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                        20), // Adjust the radius as needed
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _showDetailsDialog(widget.data);
                      },
                      icon: Icon(
                        Icons.info,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: Text(
                        translate('Voir Details', AllArabic, AllEnglish),
                      ),
                    ),
                  )),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Expanded(
              child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: SingleChildScrollView(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                ),
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    translate('Vos offres', AllArabic, AllEnglish),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                widget.data.offers.isNotEmpty
                    ? ListView.builder(
                        shrinkWrap: true,
                        itemCount: widget.data.offers.length,
                        itemBuilder: (context, index) {
                          return OfferItem(
                            city: widget.data.city,
                            cityAR: widget.data.cityAR,
                            cityEN: widget.data.cityEN,
                            spec: widget.data.spec,
                            specAR: widget.data.specAR,
                            specEN: widget.data.specEN,
                            heur: widget.data.time,
                            offer: widget.data.offers[index],
                            date: widget.data.date,
                            image: widget.data.imgs.length > 0
                                ? widget.data.imgs[0]
                                : '',
                            nbr: widget.data.duree,
                            titre: widget.data.title,
                          );
                        },
                      )
                    : Container(
                        margin: EdgeInsets.only(top: 80),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.warning, // Choose the appropriate icon
                                color: Color(0xFF005187), // Make the icon blue
                              ),
                              SizedBox(
                                  width:
                                      5), // Add some space between the icon and text
                              Text(
                                translate("Vous n'avez aucune offre !",
                                    AllArabic, AllEnglish),
                                style: TextStyle(
                                  color:
                                      Color(0xFF005187), // Make the text blue
                                ),
                              ),
                            ],
                          ),
                        )),
              ],
            )),
          ))
        ],
      ),
    ));
  }

  void _showDetailsDialog(ServiceData prestation) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 20,
              ),
              Text(
                translate('Prestation Details', AllArabic, AllEnglish),
                style: TextStyle(color: Color(0xFF005187), fontSize: 16),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow(
                  Icons.article,
                  translate('Description', AllArabic, AllEnglish),
                  prestation.description),
              Divider(), // Added line between each data
              _buildDetailRow(
                  Icons.title,
                  translate('Ville', AllArabic, AllEnglish),
                  prestation.title + prestation.city),
              Divider(), // Added line between each data

              _buildDetailRow(
                  Icons.location_on,
                  translate('Adresse', AllArabic, AllEnglish),
                  prestation.address),
              Divider(), // Added line between each data
              _buildDetailRow(
                  Icons.date_range,
                  translate('Categories', AllArabic, AllEnglish),
                  prestation.type),
              /*Divider(), // Added line between each data
              _buildDetailRow(Icons.access_time, 'Heure', prestation.hour),
              Divider(), // Added line between each data
              _buildDetailRow(
                  Icons.access_time, 'Durée', prestation.nbr + " h"),*/
              /*  SizedBox(
                height: 20,
              ),
              Center(
                child: Container(
                  height: 35,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.yellow,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(10)),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      primary:
                          Color(0xFF005187), // Change the primary color to blue
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    child: Text(
                      translate('Fermer', AllArabic, AllEnglish),
                      style: TextStyle(
                        color: Colors
                            .white, // Change text color to white for better visibility
                      ),
                    ),
                  ),
                ),
              ),*/
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Color(0xFF005187), size: 16), // Reduced icon size
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14), // Smaller text size
                ),
                SizedBox(height: 2),
                Text(
                  value.toString(),
                  style: TextStyle(fontSize: 14), // Smaller text size
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
