import 'dart:convert';

import 'package:aircub/models/Prestataire_new/list_accepted.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../prestatire_screens/Drawer_prestatire.dart';
import '../Client/prestation.dart';
import 'demands_view.dart';
import 'package:http/http.dart' as http;

class vergin_demands extends StatefulWidget {
  @override
  _vergin_demandsState createState() => _vergin_demandsState();
}

class _vergin_demandsState extends State<vergin_demands> {
  late SharedPreferences _prefs;
  TextEditingController commentController = TextEditingController();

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

  bool cetegori = true;
  List<Prestation> cardDataList = [];
  Future<void> getCategories() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    int currentPage = 1; // Starting from page 1

    try {
      while (true) {
        final response = await http.get(
          Uri.parse(
              'https://app.aircub.ma/api/prestataire/service?page=$currentPage'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': '$authToken',
          },
        );
        print("it's cool");

        if (response.statusCode == 200 || response.statusCode == 201) {
          Map<String, dynamic> data = json.decode(response.body);

          List<dynamic> prestationsData = data["prestations"]['data'];

          /*  if (prestationsData.isEmpty) {
            setState(() {
              cetegori = false;
            });
            break; // Exit the loop if no more data
          }*/

          List<Prestation> cat = prestationsData.map((prestation) {
            List<String> originalUrls = [];

            List<dynamic> mediaList = prestation['media'] as List<dynamic>;

            for (var media in mediaList) {
              print(media['original_url']);
              originalUrls.add(media['original_url'] as String);
            }
            print(originalUrls.length);
            if (originalUrls.isEmpty) {
              originalUrls
                  .add("https://spabooking.pro/assets/no-image-18732f44.png");
            }
            print(originalUrls);
            return Prestation(
                Client: "name",
                type: "types",
                id: prestation['id'],
                reference: prestation['reference'],
                clientId: prestation['client_id'],
                categorysId: prestation['categorys_id'],
                title: prestation['title'],
                description: prestation['description'],
                adresse: prestation['adresse'],
                date: prestation['date'],
                hour: prestation['hour'],
                nbr: prestation['nbr'].toString(),
                imgs: originalUrls);
          }).toList();

          setState(() {
            cetegori = false;
            cardDataList.addAll(cat); // Add data from current page
          });

          currentPage++; // Move to the next page
        } else {
          setState(() {
            cetegori = false;
          });
          print('Error 2: ${response.statusCode}');
          print(' ${response.body}');
          break; // Exit the loop on error
        }
      }
    } catch (error) {
      setState(() {
        cetegori = false;
      });
      print('Error 1: $error');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    getCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          translate('Nouveau demande', AllArabic, AllEnglish),
        ),
      ),
      drawer: PrestataireDrawer(currentPage: 13),
      body: Padding(
        padding: EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 20,
              ),
              cetegori
                  ? Container(
                      height: 400,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ))
                  : cardDataList.length == 0
                      ? Container(
                          height: 400,
                          child: Center(
                            child: Text(
                              translate('Aucune donnée disponible', AllArabic,
                                  AllEnglish),
                            ),
                          ))
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _calculateCrossAxisCount(context),
                            crossAxisSpacing: 8.0,
                            mainAxisSpacing: 8.0,
                            childAspectRatio: 0.9,
                            mainAxisExtent: 269 - 30,
                          ),
                          itemCount: cardDataList.length,
                          itemBuilder: (context, index) {
                            return SizedBox(
                              height: 150,
                              child: ServiceView(
                                prestation: cardDataList[index],
                                update: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            AcceptedTasksPage()),
                                  );
                                },
                              ),
                            );
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }

  int _calculateCrossAxisCount(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = (screenWidth / 150).floor();
    return crossAxisCount;
  }
}
