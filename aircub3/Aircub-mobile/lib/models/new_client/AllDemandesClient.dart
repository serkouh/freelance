import 'dart:convert';

import 'package:aircub/models/new_client/DetailsDemande.dart';
import 'package:aircub/models/new_client/Encours_service_widget.dart';
import 'package:aircub/models/new_client/service_model.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class MyTabPage extends StatefulWidget {
  @override
  _MyTabPageState createState() => _MyTabPageState();
}

class _MyTabPageState extends State<MyTabPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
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

  List<ServiceData> PageData = [];
  Future<void> fetchServiceData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    // Fetch data for page 1
    await _fetchPageData(1, authToken);

    // Fetch data for page 2
    await _fetchPageData(2, authToken);
  }

  Future<void> _fetchPageData(int page, String? authToken) async {
    final response = await http.get(
      Uri.parse('https://app.aircub.ma/api/Services/en Cours?page=$page'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken!,
      },
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final List<dynamic> responseData = json.decode(response.body)['data'];
      PageData.addAll(responseData
          .map<ServiceData>((data) => ServiceData.fromJson(data))
          .toList()
          .cast<ServiceData>());
      print(PageData.length);
      setState(() {});
    } else {
      throw Exception('Failed to load service data');
    }
  }

  List<ServiceData> PageDatafini = [];
  Future<void> fetchServiceData2() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    final response = await http.get(
      Uri.parse('https://app.aircub.ma/api/Services/Accepte'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': authToken,
      },
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final List<dynamic> responseData = json.decode(response.body)['data'];
      PageDatafini = responseData
          .map<ServiceData>((data) => ServiceData.fromJson(data))
          .toList()
          .cast<ServiceData>();
      print(PageDatafini);
      setState(() {});
    } else {
      throw Exception('Failed to load service data');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchServiceData();
    fetchServiceData2();
    _loadLanguage();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Set the main color to blue
        elevation: 0,
        title: Center(
          child: Image.asset(
            "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
            height: 20,
            color: Color(0xFF005187), // Set the text color to white
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF005187)),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.repeat, color: Colors.transparent),
            onPressed: () {},
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawer(
        currentPage: 3,
      ),
      body: Column(
        children: [
          /*  Container(
            height: 50,
            margin: EdgeInsets.symmetric(horizontal: 16.0),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: TabBar(
              controller: _tabController,
              padding: EdgeInsets.all(5),
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.white,
              ),
              indicatorColor: Color(0xFF005187),
              labelColor: Color(0xFF005187),
              unselectedLabelColor: Colors.grey,
              unselectedLabelStyle: TextStyle(
                color: Colors.grey,
              ),
              overlayColor: MaterialStateProperty.all(Colors.transparent),
              tabs: [
                Tab(
                  text: translate('Actuel', AllArabic, AllEnglish),
                ),
                Tab(
                  text: translate('Terminé', AllArabic, AllEnglish),
                ),
              ],
            ),
          ),*/
          Expanded(
            child: /* AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              child: TabBarView(
                key: ValueKey<int>(_tabController.index),
                controller: _tabController,
                children: [*/
                PageData.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 120.0,
                              height: 120.0,
                              child: Image.asset(
                                'assets/abd.png', // Replace 'your_image_asset.png' with the path to your image asset
                                fit:
                                    BoxFit.fitWidth, // Adjust the fit as needed
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Text(
                              translate("Aucune demande Encours", AllArabic,
                                  AllEnglish),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: PageData.length,
                        itemBuilder: (context, index) {
                          return Encours_service_widget(data: PageData[index]);
                        },
                      ),
            /*  if (PageDatafini.isEmpty)
                    Container(
                        padding: EdgeInsets.only(top: 100),
                        child: Center(
                          child: Text('Aucun Demande en cours'),
                        )),
                  if (PageDatafini.isNotEmpty)
                    ListView.builder(
                      itemCount: PageDatafini.length,
                      itemBuilder: (context, index) {
                        return Encours_service_widget(
                            data: PageDatafini[index]);
                      },
                    ),*/
            /*  ],
              ),
            ),*/
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
