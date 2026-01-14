import 'dart:convert';

import 'package:aircub/models/new_client/forum_aircub.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/screens/home_page.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../transition/drawer_tr.dart';
import '../Client/categories.dart';

class Service {
  final String name;
  final String nameAR;
  final String nameEN;
  final String imageUrl;
  final String id;

  Service(
      {required this.name,
      required this.nameEN,
      required this.nameAR,
      required this.id,
      required this.imageUrl});
}

class ListBigallCategories extends StatefulWidget {
  @override
  _ListBigallCategoriesState createState() => _ListBigallCategoriesState();
}

class _ListBigallCategoriesState extends State<ListBigallCategories> {
  List<Category> allCategories = [];
  bool cetegori = true;

  Future<void> getCategories() async {
    try {
      int currentPage = 1;
      int maxpages = 1;
      do {
        final response = await http.get(
            Uri.parse('https://app.aircub.ma/api/category?page=$currentPage'));

        if (response.statusCode == 200 || response.statusCode == 201) {
          Map<String, dynamic> data = json.decode(response.body);

          if (data['categories'] != null) {
            maxpages = data['categories']['last_page'];
            List<dynamic> categoriesData = data['categories']['data'];

            List<Category> cat = categoriesData.map((category) {
              List<int> subcatid = [];
              List<String> subcatlabel = [];
              List<String> subcatlabelEN = [];
              List<String> subcatlabelAR = [];
              List<String> subcatimg = [];
              List<bool> subcatselected = [];

              if (category['sub_categories'] != null) {
                // If there are subcategories, map them
                List<dynamic> subCategoriesData = category['sub_categories'];
                subCategoriesData.forEach((subCategory) {
                  subcatid.add(subCategory['id']);
                  subcatlabel.add(subCategory['label_fr'].toString());
                  subcatlabelEN.add(subCategory['label_en'].toString());
                  subcatlabelAR.add(subCategory['label_ar'].toString());
                  subcatimg.add(
                      "https://www.visitmorocco.com/sites/default/files/styles/thumbnail_destination_background_top5/public/thumbnails/image/la-mosquee-hassan-ii-au-coucher-du-soleil-a-casablanca-maroc.jpg");
                  subcatselected.add(false);
                });
              }
              List<dynamic> mediaList = category['media'] as List<dynamic>;
              String avatarUrl = mediaList.isNotEmpty
                  ? (mediaList[0]['original_url'])
                  : "https://static.thenounproject.com/png/741653-200.png";
              return Category(
                  labelEN: category['label_en'].toString(),
                  labelAR: category['label_ar'].toString(),
                  id: category['id'],
                  label: category['label_fr'].toString(),
                  img: avatarUrl,
                  selected: false,
                  subcatid: subcatid,
                  subcatlabel: subcatlabel,
                  subcatimg: subcatimg,
                  subcatselected: subcatselected,
                  subcatlabelAR: subcatlabelAR,
                  subcatlabelEN: subcatlabelEN);
            }).toList();
            setState(() {
              allCategories.addAll(cat);

              cetegori = false;
            });

            currentPage++;
          } else {
            setState(() {
              cetegori = false;
            });
            print('Error 8: Invalid response structure');
          }
        } else {
          setState(() {
            cetegori = false;
          });
          print('Error 9: ${response.statusCode}');
        }
      } while (currentPage <= maxpages); // Loop until all pages are fetched
    } catch (error) {
      setState(() {
        cetegori = false;
      });
      print('Error 10: $error');
    }
    setState(() {
      cetegori = false;
    });
  }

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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCategories();

    _loadLanguage();
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Set the main color to blue
        elevation: 0,
        title: Center(
          child: Text(
            translate("Spécialité", AllArabic, AllEnglish),
            style: TextStyle(
              fontSize: 24, // You can adjust the font size
              fontWeight:
                  FontWeight.bold, // You can set the font weight to bold
              color: Color(0xFF005187), // You can set the color of the text
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF005187)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: Color(0xFF005187)),
            onPressed: () {
              //      _showFilterDialog();
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawer(currentPage: 13),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(
                    10.0), // Optional: Add rounded corners
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: TextField(
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: translate('Rechercher toutes les catégories...',
                        AllArabic, AllEnglish),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: cetegori
                ? Center(child: CircularProgressIndicator())
                : allCategories.length == 0
                    ? Center(
                        child: Text(
                          translate('Aucune donnée disponible', AllArabic,
                              AllEnglish),
                        ),
                      )
                    : ListView.builder(
                        itemCount: allCategories.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => ListBigServices2(
                                            id: Service(
                                                nameAR: allCategories[index]
                                                    .labelAR
                                                    .toString(),
                                                nameEN: allCategories[index]
                                                    .labelEN
                                                    .toString(),
                                                id: allCategories[index]
                                                    .id
                                                    .toString(),
                                                imageUrl: allCategories[index]
                                                    .img
                                                    .toString(),
                                                name: allCategories[index]
                                                    .label
                                                    .toString()),
                                          )),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8.0),
                                margin: const EdgeInsets.only(bottom: 8),
                                height: 60,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                            8), // Adjust the border radius here too, if needed
                                        child: Image.network(
                                          allCategories[index].img,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),

                                    SizedBox(
                                        width:
                                            10), // Adjust the spacing between image and text as needed
                                    Container(
                                        height: 60,
                                        width:
                                            MediaQuery.of(context).size.width -
                                                80,
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: Colors
                                                  .grey, // You can set the color of the border
                                              width:
                                                  1.0, // You can set the width of the border
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Center(
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: AutoSizeText(
                                                  selectedLanguage == "English"
                                                      ? allCategories[index]
                                                          .labelEN
                                                      : selectedLanguage ==
                                                              "Arabic"
                                                          ? allCategories[index]
                                                              .labelAR
                                                          : allCategories[index]
                                                              .label,
                                                  style:
                                                      TextStyle(fontSize: 16),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  softWrap: true,
                                                ),
                                              ),
                                            ),
                                            Icon(Icons.arrow_forward),
                                          ],
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                        )),
                                  ],
                                ),
                              ));
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class ListBigServices2 extends StatefulWidget {
  final Service id;

  const ListBigServices2({Key? key, required this.id}) : super(key: key);
  @override
  _ListBigServices2State createState() => _ListBigServices2State();
}

class _ListBigServices2State extends State<ListBigServices2> {
  List<Service> services = [];
  int chosen = 0;
  bool loading = true;
  Future<void> fetchmetier() async {
    final response = await http.get(Uri.parse(
        'https://app.aircub.ma/api/metiers-by-category/${widget.id.id}'));
    if (response.statusCode == 200 || response.statusCode == 201) {
      final List<dynamic> jsonResponse = jsonDecode(response.body)['Metiers'];
      services = jsonResponse.map((data) {
        String avatarUrl = data['media'].isNotEmpty
            ? (data['media'][0]['original_url'])
            : "https://static.thenounproject.com/png/741653-200.png";
        return Service(
          name: data['label_fr'],
          nameEN: data['label_en'],
          nameAR: data['label_ar'],
          id: data['id'].toString(),
          imageUrl: avatarUrl, // You can set the image URL if available
        );
      }).toList();
      setState(() {
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text(jsonDecode(response.body)['error'].toString()),
        onDismiss: () {},
      ).show(context);
      throw Exception('Failed to load services');
    }
    setState(() {
      loading = false;
    });
  }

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

  @override
  void initState() {
    print(widget.id.id);
    super.initState();
    //  getCategories();
    fetchmetier();
    _loadLanguage();
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Set the main color to blue
        elevation: 0,
        title: Center(
          child: Text(
            translate("Métier", AllArabic, AllEnglish),
            style: TextStyle(
              fontSize: 24, // You can adjust the font size
              fontWeight:
                  FontWeight.bold, // You can set the font weight to bold
              color: Color(0xFF005187), // You can set the color of the text
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF005187)),
          onPressed: () {
            //  _scaffoldKey.currentState?.openDrawer();
            Navigator.pop(context);
          },
        ),

        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: Color(0xFF005187)),
            onPressed: () {
              //      _showFilterDialog();
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      //  drawer: CustomDrawer(currentPage: 2),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(
                    10.0), // Optional: Add rounded corners
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: TextField(
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: translate(
                        'Rechercher des services...', AllArabic, AllEnglish),
                    prefixIcon: Icon(Icons.search,
                        color: Colors.grey[600]), // Adjust icon color
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: loading
                ? Center(child: CircularProgressIndicator())
                : services.length == 0
                    ? Center(
                        child: Text(
                          translate('Aucune donnée disponible', AllArabic,
                              AllEnglish),
                        ),
                      )
                    : ListView.builder(
                        itemCount: services.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                              onTap: () async {
                                int steps = 3;
                                SharedPreferences prefs =
                                    await SharedPreferences.getInstance();
                                String? localId = prefs.getString('id');
                                if (localId == null) {
                                  steps++;
                                }
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => ForumForm(
                                            steps: steps,
                                            Service1: widget.id,
                                            Service2: services[index],
                                          )),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8.0),
                                height: 60,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(

                                          /* boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(
                                  0.5), // You can set the color of the shadow
                              spreadRadius:
                                  2, // You can adjust the spread radius
                              blurRadius: 4, // You can adjust the blur radius
                              offset: Offset(0, 2), // You can adjust the offset
                            ),
                          ],*/
                                          ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                            8), // Adjust the border radius here too, if needed
                                        child: Image.network(
                                          services[index].imageUrl,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),

                                    SizedBox(
                                        width:
                                            10), // Adjust the spacing between image and text as needed
                                    Container(
                                        height: 60,
                                        width:
                                            MediaQuery.of(context).size.width -
                                                76,
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: Colors
                                                  .grey, // You can set the color of the border
                                              width:
                                                  1.0, // You can set the width of the border
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Center(
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Text(
                                                  selectedLanguage == "English"
                                                      ? services[index].nameEN
                                                      : selectedLanguage ==
                                                              "Arabic"
                                                          ? services[index]
                                                              .nameAR
                                                          : services[index]
                                                              .name,
                                                  style:
                                                      TextStyle(fontSize: 16),
                                                ),
                                              ),
                                            ),
                                            Icon(Icons.arrow_forward),
                                          ],
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                        )),
                                  ],
                                ),
                              ));
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
