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

import '../models/Prestatire/Add_Demande.dart';
import '../models/Prestatire/Demande_model.dart';

class Demande extends StatefulWidget {
  @override
  _DemandeState createState() => _DemandeState();
}

class _DemandeState extends State<Demande> {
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

  TextEditingController _textFieldController = TextEditingController();
  String? _selectedItem;
  List<String> _dropdownItems = ["Item 1", "Item 2", "Item 3"];
  String? _errorText;

  Widget _buildDateButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }

  List<TableDataDemande> tableDataList = [];
  List<TableDataDemande> filtredtableDataList = [];
  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/demande';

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
      List<dynamic> data = jsonDecode(response.body)['demandes'];

      tableDataList = data.map((item) {
        return TableDataDemande(
          id: item['id'] ?? 0,
          reference: item['reference'] ?? '',
          amount: item['amount'] ?? 0,
          paymentMethod: item['payment_method'] ?? '',
          status: item['status'] ?? '',
          comment: item['comment'] ?? '',
          prestataireId: item['prestataire_id'] ?? 0,
          createdAt: item['created_at'] ?? '',
          updatedAt: item['updated_at'] ?? '',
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
            translate('Demande de retrait', AllArabic, AllEnglish),
          ),
          centerTitle: true,
        ),
        drawer: PrestataireDrawer(currentPage: 7),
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
                            icon: Icons.add,
                            onTap: () {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (BuildContext context) {
                                  return MyDialog();
                                },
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
                                      //   Reference	Date De Demande	Montant	Status	Méthode De Paiement	Commentaire	Action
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
                                                    translate('Reference',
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
                                                    translate('Date De Demande',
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
                                                    translate('Montant',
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
                                                    translate('Statut',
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
                                                    translate(
                                                        'Méthode De Paiement',
                                                        AllArabic,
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
                                                    translate(
                                                        'Commentaire	Action',
                                                        AllArabic,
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
                                                Text(rowData.reference),
                                              ),
                                              DataCell(
                                                Text(rowData.createdAt
                                                    .substring(0, 10)),
                                              ),
                                              DataCell(
                                                Text(rowData.amount.toString()),
                                              ),
                                              DataCell(
                                                Text(rowData.status),
                                              ),
                                              DataCell(
                                                Text(rowData.paymentMethod),
                                              ),
                                              DataCell(
                                                Text(
                                                    rowData.comment.toString()),
                                              ),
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

class TableDataDemande {
  final int id;
  final String reference;
  final int amount;
  final String paymentMethod;
  final String status;
  final dynamic comment;
  final int prestataireId;
  final String createdAt;
  final String updatedAt;

  TableDataDemande({
    required this.id,
    required this.reference,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.comment,
    required this.prestataireId,
    required this.createdAt,
    required this.updatedAt,
  });
}
