import 'dart:convert';

import 'package:aircub/models/datahome.dart';
import 'package:aircub/models/Client/fiilter_button.dart';
import 'package:aircub/prestatire_screens/Create_prestataire.dart';
import 'package:aircub/prestatire_screens/Drawer_prestatire.dart';
import 'package:aircub/prestatire_screens/Prestataire_home.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../models/Prestatire/Prestation_model.dart';
import '../transition/drawer_tr.dart';

class ListPrestationPage extends StatefulWidget {
  @override
  _ListPrestationPageState createState() => _ListPrestationPageState();
}

class _ListPrestationPageState extends State<ListPrestationPage> {
  String selectedValue = '10';

  bool calender = false;
  bool bank = false;
  bool seach = false;

  DateTime? _startDate;
  DateTime? _endDate;

  List<Category> categories = [];
  List<Ville> villes = [];
  Category? cat;
  Ville? vill;
  List<TableDataPrestation> tableDataList = [];
  List<TableDataPrestation> filtredtableDataList = [];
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

  Widget _buildDateButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }

  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/prestation';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> responseData = jsonDecode(response.body);

      List<dynamic> data = responseData['data'];

      tableDataList = data.map((item) {
        return TableDataPrestation(
          availability: item['availability'].toString() != "null"
              ? item['availability'].toString()
              : "",
          title: item['title'] ?? '',
          description: item['description'] ?? '',
          category: item['categorie']['label_fr'] ?? '',
          cities: item['prestataire']['ville_id'].toString(),
          status: item['status'] ?? '',
          createdAt: item['created_at'] ?? '',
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
        notificationPosition: NotificationPosition.bottomCenter,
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
    updatePrestataire();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        title: Text(
          translate('Prestations', AllArabic, AllEnglish),
        ),
        centerTitle: true,
      ),
      drawer: PrestataireDrawer(currentPage: 4),
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            /*  Center(
                child: ElevatedButton(
              onPressed: () {
                // Add your button click logic here
              },
              style: ElevatedButton.styleFrom(
                primary: Color(0xFF005187), // Set button color to blue
                elevation: 5, // Add shadow to the button
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10), // Set border radius
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add), // Add icon
                  SizedBox(width: 8), // Add space between icon and text
                  Text('Ajout Prestataire'), // Add text
                ],
              ),
            )),
            SizedBox(height: 20),*/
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
                          border: Border.all(color: Colors.grey, width: 0.5),
                        ),
                        child: TextField(
                          onChanged: (value) {
                            setState(() {
                              filtredtableDataList = tableDataList
                                  .where((prestataire) => prestataire.title
                                      .toLowerCase()
                                      .contains(value.toLowerCase()))
                                  .toList();
                            });
                          },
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
                        icon: Icons.add,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => Create_prestataire()),
                          );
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
                          // If empty, show a message
                          filtredtableDataList.isEmpty
                              ? Text(
                                  translate('Aucune donnée disponible',
                                      AllArabic, AllEnglish),
                                )
                              : Container(
                                  //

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
                                                translate('Disponibilité',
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
                                                translate('Titre', AllArabic,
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
                                                translate('Description',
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
                                                translate('Catégorie',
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
                                                translate('Villes', AllArabic,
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
                                                translate('Statut', AllArabic,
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
                                                translate('Créé À', AllArabic,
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
                                                translate('Action', AllArabic,
                                                    AllEnglish),
                                                maxLines: 2,
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                    rows: filtredtableDataList.map((rowData) {
                                      // Map your data to DataRow cells
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            Text(rowData.availability),
                                          ),
                                          DataCell(Text(rowData.title)),
                                          DataCell(Text(rowData.description)),
                                          DataCell(Text(
                                              rowData.category.toString())),
                                          DataCell(
                                              Text(rowData.cities.toString())),
                                          DataCell(
                                              Text(rowData.status.toString())),
                                          DataCell(Text(rowData.createdAt
                                              .toString()
                                              .substring(0, 10))),
                                          DataCell(
                                              Text(rowData.action.toString())),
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
    );
  }
}

class TableDataPrestation {
  String availability;
  String title;
  String description;
  String category;
  String cities;
  String status;
  String createdAt;
  String action;

  TableDataPrestation({
    required this.availability,
    required this.title,
    required this.description,
    required this.category,
    required this.cities,
    required this.status,
    required this.createdAt,
    required this.action,
  });
}
