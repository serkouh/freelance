import 'dart:convert';
import 'dart:typed_data';

import 'package:aircub/models/Client/fiilter_button.dart';
import 'package:aircub/prestatire_screens/Drawer_prestatire.dart';
import 'package:aircub/prestatire_screens/price_create.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';

class sold_page extends StatefulWidget {
  @override
  _sold_pageState createState() => _sold_pageState();
}

class _sold_pageState extends State<sold_page> {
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

  String solde = '0';
  String commision = '0';

  Widget _buildDateButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }

  List<PaymentData> tableDataList = [];
  List<PaymentData> filtredtableDataList = [];
  List<TransactionData> tableDataList2 = [];
  List<TransactionData> filtredtableDataList2 = [];
  Future<void> updatePrestataire() async {
    String apiUrl =
        'https://app.aircub.ma/api/prestataire/gestion-prestataire-solde';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> data = jsonDecode(response.body);
      solde = data['solde'];
      commision = data['comissionPaye'].toString();
      List<dynamic> comissions = data['comissionPayes'];
      tableDataList = comissions.map((item) {
        return PaymentData.fromJson(item);
      }).toList();
      ////////////////////////////////////////////////////
      List<dynamic> comissions2 = data['versment_Pr'];
      tableDataList2 = comissions2.map((item) {
        return TransactionData.fromJson(item);
      }).toList();
      ////////////////////////////////////////////////////
      filtredtableDataList = tableDataList;
      filtredtableDataList2 = tableDataList2;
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
    _loadLanguage();
    updatePrestataire();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xFF005187),
          title: Text(
            translate('Solde et revenus', AllArabic, AllEnglish),
          ),
          centerTitle: true,
        ),
        drawer: PrestataireDrawer(currentPage: 12),
        body: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                MyRow(
                  card1: MyCard(
                    image: "assets/download-removebg-preview (66).png",
                    title: translate('SOLDE', AllArabic, AllEnglish),
                    text: solde,
                    backgroundColor: Color(0xFFf3f0f9),
                    color: Color(0xFF083c5c),
                  ),
                  card2: MyCard(
                    image: "assets/download-removebg-preview (75).png",
                    title: translate(
                        'TOTAL DE COMISSION A PAYÉ', AllArabic, AllEnglish),
                    text: commision,
                    backgroundColor: Color(0xFFf3f0f9),
                    color: Color(0xFF083c5c),
                  ),
                ),
                SizedBox(height: 20),
                filtredtableDataList.isEmpty
                    ? Center(
                        child: Container(
                          padding: EdgeInsets.only(
                              //left: 100,
                              top: 25,
                              bottom: 25), // Add 100 padding to the left
                          child: Text(
                            translate('Aucune donnée disponible', AllArabic,
                                AllEnglish),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : Card(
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
                            /*  Row(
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
                                    'Entrez le texte de recherche...', AllArabic, AllEnglish),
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
                              print('Reset Clicked');
                            },
                          ),
                        ],
                      ),*/
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    right: 10, left: 10, top: 0, bottom: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      margin:
                                          EdgeInsets.only(top: 10, bottom: 10),
                                      child: Center(
                                        child: Text(
                                          translate("Liste des Comissions",
                                                  AllArabic, AllEnglish) +
                                              " : ",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.8 *
                                          0.8,
                                      child: Divider(
                                        thickness: 1,
                                        color: Color(0xFF005187),
                                      ),
                                    ),
                                    Container(
                                      //   Reference	Date De sold_page	Montant	Status	Méthode De Paiement	Commentaire	Action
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
                                                    translate('ID', AllArabic,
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
                                                    translate('Action',
                                                        AllArabic, AllEnglish),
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
                                                Text(rowData.id.toString()),
                                              ),
                                              DataCell(
                                                Text(rowData.ref.toString()),
                                              ),
                                              DataCell(
                                                Text(rowData.amount.toString()),
                                              ),
                                              DataCell(
                                                Text(rowData.status.toString()),
                                              ),
                                              DataCell(Container(
                                                height: 25,
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    paye(rowData.id.toString());
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    primary: Color(
                                                        0xFF005187), // Background color
                                                  ),
                                                  child: Text(
                                                    translate(
                                                        'Paye la commission',
                                                        AllArabic,
                                                        AllEnglish),
                                                    style: TextStyle(
                                                      color: Colors
                                                          .white, // Text color
                                                    ),
                                                  ),
                                                ),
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
                                      translate(
                                          "Afficher:  ", AllArabic, AllEnglish),
                                    ),
                                    DropdownButton<String>(
                                      items: ['10', '20', '30']
                                          .map((String value) {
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
                SizedBox(
                  height: 20,
                ),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: 20, bottom: 10, left: 10),
                        child: Text(
                          translate("Liste Des Demandes De Solde", AllArabic,
                                  AllEnglish) +
                              " : ",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(left: 10),
                        width: MediaQuery.of(context).size.width * 0.8 * 0.8,
                        child: Divider(
                          thickness: 1,
                          color: Color(0xFF005187),
                        ),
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
                                  return CreateDemandePage();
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
                              filtredtableDataList2.isEmpty
                                  ? Text(
                                      translate('Aucune donnée disponible',
                                          AllArabic, AllEnglish),
                                    )
                                  : Container(
                                      //   Reference	Date De sold_page	Montant	Status	Méthode De Paiement	Commentaire	Action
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
                                                    translate(
                                                        'Date de traitement',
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
                                                        'Méthode de paiement',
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
                                                    translate('Preuves',
                                                        AllArabic, AllEnglish),
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                        rows: filtredtableDataList2
                                            .map((rowData) {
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
                                              DataCell(
                                                rowData.preuve
                                                        .toString()
                                                        .isEmpty
                                                    ? Text(
                                                        "Pas de justification")
                                                    : ElevatedButton(
                                                        onPressed: () async {
                                                          showDialog(
                                                            context: context,
                                                            builder:
                                                                (BuildContext
                                                                    context) {
                                                              return Dialog(
                                                                child:
                                                                    Container(
                                                                        width:
                                                                            300,
                                                                        height:
                                                                            400,
                                                                        child: Image
                                                                            .network(
                                                                          rowData
                                                                              .preuve,
                                                                          fit: BoxFit
                                                                              .contain,
                                                                          loadingBuilder: (BuildContext context,
                                                                              Widget child,
                                                                              ImageChunkEvent? loadingProgress) {
                                                                            if (loadingProgress ==
                                                                                null) {
                                                                              return child;
                                                                            } else {
                                                                              return Center(
                                                                                child: CircularProgressIndicator(
                                                                                  value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
                                                                                ),
                                                                              );
                                                                            }
                                                                          },
                                                                          errorBuilder: (BuildContext context,
                                                                              Object exception,
                                                                              StackTrace? stackTrace) {
                                                                            print("it's  apdf" +
                                                                                rowData.preuve);
                                                                            return PDF().cachedFromUrl(
                                                                              rowData.preuve,
                                                                              placeholder: (progress) => Center(child: Text('$progress %')),
                                                                              errorWidget: (error) => Center(child: Text(error.toString())),
                                                                            ); // Show an error icon
                                                                          },
                                                                        )),
                                                              );
                                                            },
                                                          );
                                                        },
                                                        child: Text(
                                                            "Afficher la preuve"),
                                                      ),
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

  Future<Widget> _buildContent(String url) async {
    Widget content;
    try {
      content = Image.network(
        url,
        fit: BoxFit.contain,
      );
    } catch (e) {
      // If loading as an image fails, assume it's a PDF
      content = PDFView(
        filePath: url,
        // Add more configurations if needed
      );
    }
    return content;
  }

  Future<Uint8List> _loadImage(String url) async {
    // Here you should replace the logic to load image data from the URL
    // This is just a placeholder implementation for demonstration purposes
    ByteData data = await rootBundle.load(url);
    return Uint8List.view(data.buffer);
  }

  paye(String id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? localId = prefs.getString('id').toString();
      final response = await http.post(
        Uri.parse(
            'https://app.aircub.ma/api/prestataire/validate-comission/${id}'),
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
          description: const Text('Commision bien paye'),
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

class PaymentData {
  final int id;
  final int reservationId;
  final int prestataireId;
  final String status;
  final String ref;
  final String amount;
  final String createdAt;
  final String updatedAt;

  PaymentData({
    required this.id,
    required this.reservationId,
    required this.prestataireId,
    required this.ref,
    required this.status,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentData.fromJson(Map<String, dynamic> json) {
    return PaymentData(
      ref: json['reservation']['reference'],
      id: json['id'],
      reservationId: json['reservation_id'],
      prestataireId: json['prestataire_id'],
      status: json['status'],
      amount: json['amount'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class MyRow extends StatelessWidget {
  final MyCard card1;
  final MyCard card2;

  MyRow({required this.card1, required this.card2});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Container(width: MediaQuery.of(context).size.width * 0.4, child: card1),
        Expanded(child: card2),
      ],
    );
  }
}

class MyCard extends StatelessWidget {
  final String image;
  final String title;
  final String text;
  final Color backgroundColor; // New parameter for background color
  final Color color; // New parameter for background color

  MyCard({
    required this.image,
    required this.title,
    required this.text,
    required this.backgroundColor, // Default background color
    required this.color, // Default background color
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shadowColor: backgroundColor,
      elevation: 5, // Add elevation for a shadow effect
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(12.0), // Adjust the border radius as needed
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0), // Add padding to the entire card
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 5,
              ),
              CircleAvatar(
                radius: MediaQuery.of(context).size.width * 0.06,
                backgroundColor: backgroundColor,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.07,
                  child: Image.asset(
                    image,
                    color: color,
                  ),
                ),
              ),
            ]),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSizeText(
                      title,
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      maxLines: 2,
                    ),
                    SizedBox(height: 8.0),
                    Text(
                      text,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Category {
  int id;
  String labelFr;
  String labelEn;
  String labelAr;
  int percentage;

  Category({
    required this.id,
    required this.labelFr,
    required this.labelEn,
    required this.labelAr,
    required this.percentage,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      labelFr: json['label_fr'].toString(),
      labelEn: json['label_en'].toString(),
      labelAr: json['label_ar'].toString(),
      percentage: json['percentage'],
    );
  }
}

class Ville {
  int id;
  String labelFr;
  String labelEn;
  String labelAr;

  Ville({
    required this.id,
    required this.labelFr,
    required this.labelEn,
    required this.labelAr,
  });

  factory Ville.fromJson(Map<String, dynamic> json) {
    return Ville(
      id: json['id'],
      labelFr: json['label_fr'].toString(),
      labelEn: json['label_en'].toString(),
      labelAr: json['label_ar'].toString(),
    );
  }
}

class TableDataReservation {
  final String reference;
  final String date;
  final String paymentMethod;
  final String totalSales;
  final String aircubCommission;
  final String grossRevenue;

  TableDataReservation({
    required this.reference,
    required this.date,
    required this.paymentMethod,
    required this.totalSales,
    required this.aircubCommission,
    required this.grossRevenue,
  });
}

class Reservation {
  String id;
  String reference;
  String prestataire;
  double montant;
  String status;
  String Action;

  Reservation({
    required this.id,
    required this.reference,
    required this.prestataire,
    required this.montant,
    required this.status,
    required this.Action,
  });
}

class TransactionData {
  final int id;
  final int prestataireId;
  final String reference;
  final String dateTraitement;
  final String amount;
  final String paymentMethod;
  final String status;
  final String comment;
  final String createdAt;
  final String updatedAt;
  final String preuve;

  TransactionData({
    required this.id,
    required this.prestataireId,
    required this.reference,
    required this.dateTraitement,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    required this.comment,
    required this.createdAt,
    required this.updatedAt,
    required this.preuve,
  });

  factory TransactionData.fromJson(Map<String, dynamic> json) {
    List<dynamic> mediaList = json['media'] as List<dynamic>;

    String mainImage = mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

    return TransactionData(
        id: json['id'],
        prestataireId: json['prestataire_id'],
        reference: json['reference'].toString(),
        dateTraitement: json['date_traitement'].toString(),
        amount: json['amount'],
        paymentMethod: json['payment_method'].toString(),
        status: json['status'].toString(),
        comment: json['comment'].toString(),
        createdAt: json['created_at'].toString(),
        updatedAt: json['updated_at'].toString(),
        preuve: mainImage);
  }
}
