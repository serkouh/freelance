import 'package:aircub3/models/datahome.dart';
import 'package:aircub3/models/Client/fiilter_button.dart';
import 'package:aircub3/prestatire_screens/Drawer_prestatire.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/Prestatire/Operation_model.dart';

class Operation extends StatefulWidget {
  @override
  _OperationState createState() => _OperationState();
}

class _OperationState extends State<Operation> {
  String selectedValue = '10';

  bool calender = false;
  bool bank = false;
  bool seach = false;

  DateTime? _startDate;
  DateTime? _endDate;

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

  Widget _buildDateButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        title: Text(
          translate('Operation', AllArabic, AllEnglish),
        ),
        centerTitle: true,
      ),
      drawer: PrestataireDrawer(currentPage: 6),
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 10),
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
                          border: Border.all(color: Colors.grey, width: 0.5),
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
                          // If empty, show a message
                          Operation_model.data.isEmpty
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
                                    rows: Operation_model.data.map((rowData) {
                                      // Map your data to DataRow cells
                                      return DataRow(
                                        cells: [
                                          DataCell(
                                            Text(rowData.reference),
                                          ),
                                          DataCell(Text(rowData.client)),
                                          DataCell(Text(rowData.titre)),
                                          DataCell(
                                              Text(rowData.status.toString())),
                                          DataCell(Text(rowData.paymentMethod
                                              .toString())),
                                          DataCell(Text(rowData.reservationDate
                                              .toString())),
                                          DataCell(Text(rowData.traitementDate
                                              .toString())),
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
                          Text("Afficher:  "),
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
                      Text('100'),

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
