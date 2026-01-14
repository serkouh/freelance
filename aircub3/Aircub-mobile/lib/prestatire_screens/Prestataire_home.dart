import 'dart:convert';

import 'package:aircub/prestatire_screens/Drawer_prestatire.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../transition/drawer_tr.dart';

class PrestataireHomepage extends StatefulWidget {
  @override
  _PrestataireHomepageState createState() => _PrestataireHomepageState();
}

class _PrestataireHomepageState extends State<PrestataireHomepage> {
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  bool loading = true;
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

  DateTime? _startDate;
  DateTime? _endDate;
  bool bank = false;
  bool calender = false;
  bool seach = false;
  String CA = '0';
  String SOLDE = '0';
  String COMMISSION = '0';
  String PAY = '0';
  String PRESTATAIRE = '0';
  String VENTE = '0';
  String ONLINE = '0';
  String LIVRAISON = '0';
  String COMMANDES = '0';
  String TERMINES = '0';
  String REMBOURSS = '0';
  String ANNULLS = '0';
  String selectedValue = '10';
  List<Category> categories = [];
  List<Ville> villes = [];
  Category? cat;
  Ville? vill;
  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      locale: selectedLanguage == "English"
          ? Locale('en', '')
          : selectedLanguage == "Arabic"
              ? Locale('ar', '')
              : Locale("fr", 'FR'),
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      locale: selectedLanguage == "English"
          ? Locale('en', '')
          : selectedLanguage == "Arabic"
              ? Locale('ar', '')
              : Locale("fr", 'FR'),
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  List<TableDataReservation> tableDataList = [];
  List<TableDataReservation> filtredtableDataList = [];
  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/Vue-global';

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
      Map<String, dynamic> responseData = jsonDecode(response.body);

      // Parse and store categories
      if (responseData.containsKey('categories')) {
        categories = List<Category>.from(
          responseData['categories']
              .map((category) => Category.fromJson(category)),
        );
      }

      // Parse and store villes
      if (responseData.containsKey('villes')) {
        villes = List<Ville>.from(
          responseData['villes'].map((ville) => Ville.fromJson(ville)),
        );
      }
      CA = (responseData['totalCA'].toString() != "null"
          ? responseData['totalCA'].toString()
          : '0');
      SOLDE = (responseData['totalSolde'].toString() != "null"
          ? responseData['totalSolde'].toString()
          : '0');
      COMMISSION = (responseData['totalComission'].toString() != "null"
          ? responseData['totalComission'].toString()
          : '0');
      PAY = (responseData['totalComissionPaye'].toString() != "null"
          ? responseData['totalComissionPaye'].toString()
          : '0');
      PRESTATAIRE = (responseData['totalBrut'].toString() != "null"
          ? responseData['totalBrut'].toString()
          : '0');
      VENTE = (responseData['moyennePrixVente'].toString() != "null"
          ? responseData['moyennePrixVente'].toString()
          : '0');
      ONLINE =
          (responseData['commandsEncoursPaiementonline'].toString() != "null"
              ? responseData['commandsEncoursPaiementonline'].toString()
              : '0');
      LIVRAISON =
          (responseData['commandsEncoursPaiementAlalivraison'].toString() !=
                  "null"
              ? responseData['commandsEncoursPaiementAlalivraison'].toString()
              : '0');
      COMMANDES = (responseData['commandsAlalivraison'].toString() != "null"
          ? responseData['commandsAlalivraison'].toString()
          : '0');
      TERMINES =
          (responseData['commandsTraitéePaiementonline'].toString() != "null"
              ? responseData['commandsTraitéePaiementonline'].toString()
              : '0');
      REMBOURSS = (responseData['commandsRembourssé'].toString() != "null"
          ? responseData['commandsRembourssé'].toString()
          : '0');
      ANNULLS = (responseData['commandsNonConfirmée'].toString() != "null"
          ? responseData['commandsNonConfirmée'].toString()
          : '0');
      setState(() {
        loading = false;
      });
      List<dynamic> Reservations = jsonDecode(response.body)['reservations'];
      tableDataList = Reservations.map((item) {
        print("salam");
        return TableDataReservation(
          reference: item['reference'].toString(),
          date: item['date'].toString(),
          paymentMethod: item['payment_method'].toString(),
          totalSales: item['price'].toString(),
          aircubCommission: item['comission'].toString(),
          grossRevenue: item['brut'].toString(),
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

  Future<void> updateView() async {
    setState(() {
      loading = true;
    });
    String apiUrl = 'https://app.aircub.ma/api/prestataire/Vue-global/search/';
    if (cat != null) {
      apiUrl += '?category=${cat!.id}'; // Add category parameter
    }

    if (vill != null) {
      apiUrl += apiUrl.contains('?')
          ? '&ville=${vill!.id}'
          : '?ville=${vill!.id}'; // Add ville parameter
    }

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
      Map<String, dynamic> responseData = jsonDecode(response.body);

      // Parse and store categories

      CA = responseData['totalCA'].toString();
      SOLDE = responseData['totalSolde'];
      COMMISSION = responseData['totalComission'].toString();
      PAY = responseData['totalComissionPaye'].toString();
      PRESTATAIRE = responseData['totalBrut'].toString();
      VENTE = responseData['moyennePrixVente'].toString();
      ONLINE = responseData['commandsEncoursPaiementonline'].toString();
      LIVRAISON =
          responseData['commandsEncoursPaiementAlalivraison'].toString();
      COMMANDES = responseData['commandsAlalivraison'].toString();
      TERMINES = responseData['commandsTraitéePaiementonline'].toString();
      REMBOURSS = responseData['commandsRembourssé'].toString();
      ANNULLS = responseData['commandsNonConfirmée'].toString();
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
    setState(() {
      loading = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    updatePrestataire();
    _loadLanguage();
    storeValueInSharedPreferences();
  }

  Future<void> storeValueInSharedPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('storedValue', 1);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          // Prevent the default behavior of navigating back
          return false;
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Color(0xFF005187),
            title: Text(
              translate('Vue Global', AllArabic, AllEnglish),
            ),
            centerTitle: true,
          ),
          drawer: PrestataireDrawer(currentPage: 3),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(height: 20),
                if (loading) CircularProgressIndicator(),
                if (!loading)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 50,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.grey,
                          ),
                        ),
                        child: DropdownButton<Category>(
                          value: cat,
                          underline: SizedBox(), // Removes the underline
                          items: categories.map((Category value) {
                            return DropdownMenuItem<Category>(
                              value: value,
                              child: Text(value.labelFr),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setState(() {
                              cat = newValue;
                            });
                            updateView();
                          },
                          hint: Text(
                            translate('les categories', AllArabic, AllEnglish),
                          ),
                        ),
                      ),
                      SizedBox(width: 20),
                      Container(
                        height: 50,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.grey,
                          ),
                        ),
                        child: DropdownButton<Ville>(
                          value: vill,
                          underline: SizedBox(), // Removes the underline
                          items: villes.map((Ville value) {
                            return DropdownMenuItem<Ville>(
                              value: value,
                              child: Text(value.labelFr),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setState(() {
                              vill = newValue;
                            });
                            updateView();
                          },
                          hint: Text(
                            translate('Les villes', AllArabic, AllEnglish),
                          ),
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 20),
                MyRow(
                  card1: MyCard(
                    image: "assets/download-removebg-preview (66).png",
                    title: translate('TOTAL CA', AllArabic, AllEnglish),
                    text: CA,
                    backgroundColor: Color(0xFFf3f0f9),
                    color: Color(0xFF083c5c),
                  ),
                  card2: MyCard(
                    image: "assets/download-removebg-preview (75).png",
                    title: translate('TOTAL SOLDE', AllArabic, AllEnglish),
                    text: SOLDE,
                    backgroundColor: Color(0xFFf3f0f9),
                    color: Color(0xFF083c5c),
                  ),
                ),
                MyRow(
                  card1: MyCard(
                    image: "assets/download-removebg-preview (68).png",
                    title: translate('TOTAL COMMISSION', AllArabic, AllEnglish),
                    text: COMMISSION,
                    backgroundColor: Color(0xFFf3f0f9),
                    color: Color(0xFF083c5c),
                  ),
                  card2: MyCard(
                    image: "assets/download-removebg-preview (70).png",
                    title: translate(
                        'TOTAL DE COMISSION A PAYÉ', AllArabic, AllEnglish),
                    text: PAY,
                    backgroundColor: Color(0xFFf3f0f9),
                    color: Color(0xFF083c5c),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                MyRow(
                  card1: MyCard(
                    image: "assets/download-removebg-preview (73).png",
                    title: translate(
                        'TOTAL BRUTS PRESTATAIRE', AllArabic, AllEnglish),
                    text: PRESTATAIRE,
                    backgroundColor: Color(0xFFffedf0),
                    color: Color(0xFFfc2e53),
                  ),
                  card2: MyCard(
                    image: "assets/download-removebg-preview (66).png",
                    title: translate(
                        'MOYENNE PRIX DE VENTE', AllArabic, AllEnglish),
                    text: VENTE,
                    backgroundColor: Color(0xFFffedf0),
                    color: Color(0xFFfc2e53),
                  ),
                ),
                MyRow(
                  card1: MyCard(
                    image: "assets/download-removebg-preview (72).png",
                    title: translate('COMMANDES ENCOURS ET PAIEMENT ONLINE',
                        AllArabic, AllEnglish),
                    text: ONLINE,
                    backgroundColor: Color(0xFFffedf0),
                    color: Color(0xFFfc2e53),
                  ),
                  card2: MyCard(
                    image: "assets/download-removebg-preview (71).png",
                    title: translate(
                        'COMMANDES ENCOURS ET PAIEMENT A LA LIVRAISON',
                        AllArabic,
                        AllEnglish),
                    text: LIVRAISON,
                    backgroundColor: Color(0xFFffedf0),
                    color: Color(0xFFfc2e53),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                MyRow(
                  card1: MyCard(
                    image: "assets/download-removebg-preview (74).png",
                    title: translate(
                        'COMMANDES A LA LIVRAISON', AllArabic, AllEnglish),
                    text: COMMANDES,
                    backgroundColor: Color(0xFFfff9ed),
                    color: Color(0xFFffcf6d),
                  ),
                  card2: MyCard(
                    image: "assets/download-removebg-preview (69).png",
                    title: translate('COMMANDES TERMINÉES PAR PAIEMENT ONLINE',
                        AllArabic, AllEnglish),
                    text: TERMINES,
                    backgroundColor: Color(0xFFfff9ed),
                    color: Color(0xFFffcf6d),
                  ),
                ),
                MyRow(
                  card1: MyCard(
                    image: "assets/download-removebg-preview (68).png",
                    title: translate(
                        'COMMANDES REMBOURSSÉ', AllArabic, AllEnglish),
                    text: REMBOURSS,
                    backgroundColor: Color(0xFFfff9ed),
                    color: Color(0xFFffcf6d),
                  ),
                  card2: MyCard(
                    image: "assets/download-removebg-preview (67).png",
                    title:
                        translate('COMMANDES ANNULLÉS', AllArabic, AllEnglish),
                    text: ANNULLS,
                    backgroundColor: Color(0xFFfff9ed),
                    color: Color(0xFFffcf6d),
                  ),
                ),
                SizedBox(height: 10),
                Center(
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: Divider(
                      thickness: 1,
                      color: Color(0xFF005187),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  translate('Liste De Vente', AllArabic, AllEnglish) + " :",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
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
                        /*  if (filtredtableDataList.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ClickableContainer(
                            color: calender ? Color(0xFFfc2e53) : Colors.grey,
                            icon: Icons.calendar_today,
                            onTap: () {
                              setState(() {
                                calender = !calender;
                              });
                              print('Calendar Clicked');
                            },
                          ),
                          ClickableContainer(
                            color: bank ? Color(0xFF083c5c) : Colors.grey,
                            icon: Icons.payment,
                            onTap: () {
                              setState(() {
                                bank = !bank;
                              });
                              print('Payment Type Clicked');
                            },
                          ),

                          // Container 3: Search Icon
                          ClickableContainer(
                            color: seach ? Color(0xFFffcf6d) : Colors.grey,
                            icon: Icons.search,
                            onTap: () {
                              setState(() {
                                seach = !seach;
                              });
                              print('Search Clicked');
                            },
                          ),

                          // Container 4: Reset Icon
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
                    if (calender || bank || seach)
                      SizedBox(
                        height: 15,
                      ),
                    if (calender)
                      AnimatedContainer(
                          duration: Duration(milliseconds: 500),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildDateButton(
                                'De: ${_startDate == null ? translate("Choisir une date", AllArabic, AllEnglish) : _startDate.toString().substring(0, 10)}',
                                () => _selectStartDate(context),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              _buildDateButton(
                                'A: ${_endDate == null ? translate("Choisir une date", AllArabic, AllEnglish) : _endDate.toString().substring(0, 10)}',
                                () => _selectEndDate(context),
                              ),
                            ],
                          )),
                    if (bank)
                      Container(
                        child: Padding(
                          padding: EdgeInsets.all(8), // Add 8-pixel margin
                          child: Container(
                            width: 270,
                            height: 40,
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.grey,
                              ),
                            ),
                            child: DropdownButton<String>(
                              underline: SizedBox(), // Removes the underline
                              items: ['Option 1', 'Option 2', 'Option 3']
                                  .map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (newValue) {
                                // Handle dropdown value change
                              },
                              hint: Text(translate(
                                  'Tout les methode de paiment',
                                  AllArabic,
                                  AllEnglish)),
                            ),
                          ),
                        ),
                      ),
                    if (seach)
                      Container(
                        width: 270,
                        height: 40,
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
                      ),*/
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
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
                                                  alignment:
                                                      WrapAlignment.center,
                                                  children: [
                                                    Text(
                                                      translate(
                                                          'Reference De Reservation',
                                                          AllArabic,
                                                          AllEnglish),
                                                      maxLines: 2,
                                                      textAlign:
                                                          TextAlign.center,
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
                                                  alignment:
                                                      WrapAlignment.center,
                                                  children: [
                                                    Text(
                                                      translate(
                                                          'Date De Paiement',
                                                          AllArabic,
                                                          AllEnglish),
                                                      maxLines: 2,
                                                      textAlign:
                                                          TextAlign.center,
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
                                                  alignment:
                                                      WrapAlignment.center,
                                                  children: [
                                                    Text(
                                                      translate(
                                                          'Methode Paiement',
                                                          AllArabic,
                                                          AllEnglish),
                                                      maxLines: 2,
                                                      textAlign:
                                                          TextAlign.center,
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
                                                  alignment:
                                                      WrapAlignment.center,
                                                  children: [
                                                    Text(
                                                      translate(
                                                          'Total De Vente',
                                                          AllArabic,
                                                          AllEnglish),
                                                      maxLines: 2,
                                                      textAlign:
                                                          TextAlign.center,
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
                                                  alignment:
                                                      WrapAlignment.center,
                                                  children: [
                                                    Text(
                                                      translate(
                                                          'Commission Aircub',
                                                          AllArabic,
                                                          AllEnglish),
                                                      maxLines: 2,
                                                      textAlign:
                                                          TextAlign.center,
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
                                                  alignment:
                                                      WrapAlignment.center,
                                                  children: [
                                                    Text(
                                                      translate(
                                                          'Revenus Bruts',
                                                          AllArabic,
                                                          AllEnglish),
                                                      maxLines: 2,
                                                      textAlign:
                                                          TextAlign.center,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                          rows: filtredtableDataList
                                              .map((rowData) {
                                            // Map your data to DataRow cells
                                            return DataRow(
                                              cells: [
                                                DataCell(
                                                  Text(rowData.reference),
                                                ),
                                                DataCell(
                                                  Text(rowData.date),
                                                ),
                                                DataCell(
                                                  Text(rowData.paymentMethod),
                                                ),
                                                DataCell(
                                                  Text(rowData.totalSales),
                                                ),
                                                DataCell(
                                                  Text(
                                                      rowData.aircubCommission),
                                                ),
                                                DataCell(
                                                  Text(rowData.grossRevenue),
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
                        if (filtredtableDataList.isNotEmpty)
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
                                    items:
                                        ['10', '20', '30'].map((String value) {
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
                              Text(filtredtableDataList.length.toString()),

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
                    )),
              ],
            ),
          ),
        ));
  }

  Widget _buildDateButton(String label, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey,
          ),
        ),
        child: Text(label),
      ),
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
        Expanded(child: card1),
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
        padding: const EdgeInsets.all(16), // Add padding to the entire card
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AutoSizeText(
              title,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              maxLines: 3,
            ),
            SizedBox(
              height: 16,
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              CircleAvatar(
                radius: MediaQuery.of(context).size.width * 0.04,
                backgroundColor: backgroundColor,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.05,
                  child: Image.asset(
                    image,
                    color: color,
                  ),
                ),
              ),
              SizedBox(width: 16),
              Text(
                text,
                style: TextStyle(fontSize: 14),
              ),
            ]),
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
