import 'dart:convert';

import 'package:aircub3/models/datahome.dart';
import 'package:aircub3/models/Client/fiilter_button.dart';
import 'package:aircub3/prestatire_screens/Drawer_prestatire.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../models/Prestatire/MesAvis_model.dart';

class MesAvis extends StatefulWidget {
  @override
  _MesAvisState createState() => _MesAvisState();
}

class _MesAvisState extends State<MesAvis> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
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

  String selectedValue = '10';

  bool calender = false;
  bool bank = false;
  bool seach = false;

  DateTime? _startDate;
  DateTime? _endDate;

  void _selectStartDate(BuildContext context) {
    // Implement your logic for selecting start date
  }

  void _selectEndDate(BuildContext context) {
    // Implement your logic for selecting end date
  }

  Widget _buildDateButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }

  List<TableDataAvis> tableDataList = [];
  List<TableDataAvis> filtredtableDataList = [];
  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/avis';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      List<dynamic> responseData = jsonDecode(response.body);

      List<dynamic> data = responseData;

      tableDataList = data.map((item) {
        return TableDataAvis(
          nom: item['title'] ?? '',
          prestation: item['avantage'] ?? '',
          commentaire: item['comment'] ?? '',
          action: item['action'] ?? '',
        );
      }).toList();
      filtredtableDataList = tableDataList;
      setState(() {});
    } else {
      print('Error: ${response.body}');
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(" ${response.body}"),
        onDismiss: () {},
      ).show(context);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    updatePrestataire();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xFF005187),
          title: Text(
            translate('Mes Avis', AllArabic, AllEnglish),
          ),
          centerTitle: true,
        ),
        drawer: PrestataireDrawer(currentPage: 8),
        body: Container(
          margin: EdgeInsets.symmetric(horizontal: 10),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 200,
                            height: 40,
                            margin: EdgeInsets.only(left: 20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.grey, width: 0.5),
                            ),
                            child: TextField(
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.all(10),
                                hintText: translate(
                                    'Entrez le texte de recherche...',
                                    AllArabic,
                                    AllEnglish),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ClickableContainer(
                            color: Color(0xFF005187),
                            icon: Icons.refresh,
                            onTap: () {
                              setState(() {
                                seach = false;
                                calender = false;
                                bank = false;
                              });
                              print('Reset Clicked');
                            },
                          ),
                        ],
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Padding(
                          padding: const EdgeInsets.only(
                              right: 10, left: 10, top: 0, bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Check if the data is empty
                              // Nom	Prestation	Commentaire	Action
                              filtredtableDataList.isEmpty
                                  ? Text(
                                      translate('Aucune donnée disponible',
                                          AllArabic, AllEnglish),
                                    )
                                  : Container(
                                      //   Disponibilité	Titre	Description	Catégorie	Villes	Status	Créé À	Action
                                      child: DataTable(
                                        columns: [
                                          DataColumn(
                                            label: Container(
                                              width: 120,
                                              child: Wrap(
                                                direction: Axis
                                                    .vertical, // Wrap vertically
                                                alignment: WrapAlignment.center,
                                                children: [
                                                  Text(
                                                    translate('Nom', AllArabic,
                                                        AllEnglish),
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Container(
                                              width: 120,
                                              child: Wrap(
                                                direction: Axis
                                                    .vertical, // Wrap vertically
                                                alignment: WrapAlignment.center,
                                                children: [
                                                  Text(
                                                    translate('Prestation',
                                                        AllArabic, AllEnglish),
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Container(
                                              width: 120,
                                              child: Wrap(
                                                direction: Axis
                                                    .vertical, // Wrap vertically
                                                alignment: WrapAlignment.center,
                                                children: [
                                                  Text(
                                                    translate('Commentaire',
                                                        AllArabic, AllEnglish),
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Container(
                                              width: 120,
                                              child: Wrap(
                                                direction: Axis
                                                    .vertical, // Wrap vertically
                                                alignment: WrapAlignment.center,
                                                children: [
                                                  Text(
                                                    translate('Note', AllArabic,
                                                        AllEnglish),
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                        rows:
                                            filtredtableDataList.map((rowData) {
                                          // Map your data to DataRow cells
                                          return DataRow(
                                            cells: [
                                              DataCell(
                                                Text(rowData.nom),
                                              ),
                                              DataCell(
                                                  Text(rowData.prestation)),
                                              DataCell(
                                                  Text(rowData.commentaire)),
                                              DataCell(Text('4')),
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Row(
                            children: [
                              Text(
                                translate("Afficher:  ", AllArabic, AllEnglish),
                              ),
                              DropdownButton<String>(
                                items: ['10', '20', '30'].map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                value: selectedValue,
                                onChanged: (String? value) {
                                  setState(() {
                                    selectedValue = value!;
                                  });
                                  print('Selected page: $value');
                                },
                                // hint: Text('Afficher'),
                              ),
                            ],
                          ),

                          // Total elements count
                          Text(tableDataList.length.toString()),

                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.arrow_back_ios),
                                onPressed: () {
                                  // Handle back button press
                                  print('Back button pressed');
                                },
                              ),
                              IconButton(
                                icon: Icon(Icons.arrow_forward_ios),
                                onPressed: () {
                                  // Handle forward button press
                                  print('Forward button pressed');
                                },
                              )
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}

class TableDataAvis {
  String nom;
  String prestation;
  String commentaire;
  String action;

  TableDataAvis({
    required this.nom,
    required this.prestation,
    required this.commentaire,
    required this.action,
  });
}
