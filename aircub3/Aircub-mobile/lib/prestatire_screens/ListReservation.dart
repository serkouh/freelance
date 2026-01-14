import 'dart:convert';

import 'package:aircub/models/datahome.dart';
import 'package:aircub/models/Client/fiilter_button.dart';
import 'package:aircub/prestatire_screens/Drawer_prestatire.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/Prestatire/Reservation_model.dart';
import 'package:http/http.dart' as http;

class ListReservation extends StatefulWidget {
  @override
  _ListReservationState createState() => _ListReservationState();
}

class _ListReservationState extends State<ListReservation> {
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

  List<TableDataReservation> tableDataList = [];
  List<TableDataReservation> filtredtableDataList = [];
  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/reservation';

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
      List<dynamic> responseData = jsonDecode(response.body)['reservation'];

      tableDataList = responseData.map((item) {
        print("salam");
        return TableDataReservation(
          id: item['id'].toString(),
          ref: item['reference'] ?? '',
          client: ((item['client']['firstname'] ?? '') +
                  " " +
                  (item['client']['lastname'] ?? ''))
              .toString(),
          titre: (item['prestation']['title'] ?? '').toString(),
          status: item['status'] ?? '',
          methodeDePaiement: item['payment_method'] ?? '',
          dateDeReservation: item['created_at'] ?? '',
          dateDeTraitement: item['updated_at'] ?? '',
          action: item['comment'] ?? '',
        );
      }).toList();
      setState(() {
        filtredtableDataList = tableDataList;
      });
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
    _loadLanguage();
    updatePrestataire();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        title: Text(
          translate('Réservation', AllArabic, AllEnglish),
        ),
        centerTitle: true,
      ),
      drawer: PrestataireDrawer(currentPage: 5),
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
                          filtredtableDataList.isEmpty
                              ? Text(
                                  translate('Aucune donnée disponible',
                                      AllArabic, AllEnglish),
                                )
                              : Container(
                                  //    width: MediaQuery.of(context).size.width * 1.5,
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
                                                translate('Référence',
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
                                                translate('Client', AllArabic,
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
                                            direction: Axis.vertical,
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
                                                translate('Méthode de paiement',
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
                                                translate('Date de réservation',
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
                                                translate('Date de traitement',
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
                                            Text(rowData.ref),
                                          ),
                                          DataCell(
                                            Text(rowData.client),
                                          ),
                                          DataCell(
                                            Text(rowData.titre),
                                          ),
                                          DataCell(
                                            Text(rowData.status),
                                          ),
                                          DataCell(
                                            Text(rowData.methodeDePaiement),
                                          ),
                                          DataCell(
                                            Text(rowData.dateDeReservation
                                                        .length >
                                                    10
                                                ? rowData.dateDeReservation
                                                    .substring(0, 10)
                                                : rowData.dateDeReservation),
                                          ),
                                          DataCell(
                                            Text(rowData.dateDeTraitement
                                                        .length >
                                                    10
                                                ? rowData.dateDeTraitement
                                                    .substring(0, 10)
                                                : rowData.dateDeTraitement),
                                          ),
                                          DataCell(rowData.status == "Confirmée"
                                              ? Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceEvenly,
                                                  children: [
                                                    GestureDetector(
                                                        onTap: () {
                                                          checkDialog(
                                                              rowData.id,
                                                              rowData.status);
                                                        },
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors.green
                                                                .withOpacity(
                                                                    0.2),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                          ),
                                                          padding:
                                                              EdgeInsets.all(5),
                                                          child: Icon(
                                                            Icons.check,
                                                            color: Colors.green,
                                                            size: 30,
                                                          ),
                                                        )),
                                                    GestureDetector(
                                                        onTap: () {
                                                          cancelDialog(
                                                              rowData.id);
                                                        },
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors.red
                                                                .withOpacity(
                                                                    0.2), // Light red background color
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                          ),
                                                          padding:
                                                              EdgeInsets.all(5),
                                                          child: Icon(
                                                            Icons.cancel,
                                                            color: Colors.red,
                                                            size: 30,
                                                          ),
                                                        )),
                                                  ],
                                                )
                                              : Container(
                                                  child: Text("Déjà traité"),
                                                )),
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

  checkDialog(String id, String status) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0), // Add border radius
          ),
          title: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Image.asset(
                  'assets/icons8-confirm-48.png', // Add image in the title
                  width: 30,
                  height: 30,
                ),
              ),
              Text(
                translate("Confirmation", AllArabic, AllEnglish),
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Container(
            height: 100,
            child: Column(
              children: [
                Text(
                  translate("Confirmez que vous avez traité cette réservation",
                      AllArabic, AllEnglish),
                ),
                SizedBox(
                  height: 15,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      icon: Icon(Icons.cancel,
                          color: Colors.red), // Add icon to Cancel button
                      label: Text(translate("Annuler", AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.red)),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        if (status == "Confirmée") {
                          validate(id);
                        } else {}
                      },
                      icon: Icon(Icons.check_circle,
                          color: Colors.green), // Add icon to Confirm button
                      label: Text(translate("Comfirmer", AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.green)),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  cancelDialog(String id) {
    TextEditingController _textFieldController =
        TextEditingController(); // Add text editing controller

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(20.0), // Ajouter un rayon de bordure
          ),
          title: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Image.asset(
                  'assets/Basic_Ui_1250-removebg-preview.png', // Ajouter une image dans le titre
                  width: 30,
                  height: 30,
                ),
              ),
              Text(
                translate("Annulation", AllArabic, AllEnglish),
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Container(
            //  height: 175,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  translate(
                      "Confirmez-vous l'annulation de cette réservation ?",
                      AllArabic,
                      AllEnglish),
                ), // Update the content message
                SizedBox(
                  height: 15,
                ),
                TextField(
                  maxLines: 3,
                  minLines: 1,
                  controller: _textFieldController,
                  decoration: InputDecoration(
                    hintText: translate("Pourquoi refusez-vous ?", AllArabic,
                        AllEnglish), // Add hint text
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context)
                            .pop(); // Fermer la boîte de dialogue
                      },
                      icon: Icon(Icons.cancel,
                          color: Colors
                              .red), // Ajouter une icône au bouton Annuler
                      label: Text(translate("Annuler", AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.red)),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        refuse(id, _textFieldController.text);
                      },
                      icon: Icon(Icons.check_circle,
                          color: Colors
                              .green), // Ajouter une icône au bouton Confirmer
                      label: Text(translate("Comfirmer", AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.green)),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  validate(String id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();
      final response = await http.post(
        Uri.parse(
            'https://app.aircub.ma/api/prestataire/validate-reservation/${id}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': authToken
        },
      );
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Bien accepte'),
          onDismiss: () {},
        ).show(context);
        updatePrestataire();
      } else {
        print('Error 9: ${response.statusCode}');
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
    } catch (error) {
      print('Error 8: $error');
    }
  }

  refuse(String id, String comment) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();
      final response = await http.post(
          Uri.parse(
              'https://app.aircub.ma/api/prestataire/refuse-reservation/${id}'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': authToken
          },
          body: jsonEncode({"comment": comment}));
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        ElegantNotification.success(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Success'),
          description: const Text('Bien refuser'),
          onDismiss: () {},
        ).show(context);
        updatePrestataire();
      } else {
        print('Error 9: ${response.statusCode}');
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
    } catch (error) {
      print('Error 8: $error');
    }
  }
}

class TableDataReservation {
  String id;
  String ref;
  String client;
  String titre;
  String status;
  String methodeDePaiement;
  String dateDeReservation;
  String dateDeTraitement;
  String action;

  TableDataReservation({
    required this.id,
    required this.ref,
    required this.client,
    required this.titre,
    required this.status,
    required this.methodeDePaiement,
    required this.dateDeReservation,
    required this.dateDeTraitement,
    required this.action,
  });
}
