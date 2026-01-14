import 'dart:convert';

import 'package:aircub3/models/Client/HoverCradSubCat.dart';
import 'package:aircub3/models/Client/card.dart';
import 'package:aircub3/models/Client/categories.dart';
import 'package:aircub3/models/Client/new_service_card.dart';
import 'package:aircub3/models/Client/search_field.dart';
import 'package:aircub3/models/Client/service_card.dart';
import 'package:aircub3/models/Client/services.dart';
import 'package:aircub3/screens/drawer.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../transition/drawer_tr.dart';

class AllCategories extends StatefulWidget {
  @override
  _AllCategoriesState createState() => _AllCategoriesState();
}

class _AllCategoriesState extends State<AllCategories> {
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

  bool isLoading = true;

  String demoimg =
      "https://siteaircub.devtitechnologie.pro/assets/no-image-pHRFWSog.png";
  String? selectedOption;
  List<Category> cardDataList = [];
  List<Category> allCategories = [];

  @override
  void initState() {
    super.initState();
    getCategories();
    _loadLanguage();
  }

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
                  List<dynamic> mediaList2 =
                      subCategory['media'] as List<dynamic>;
                  print(mediaList2);
                  String avatarUrl2 = mediaList2.isNotEmpty
                      ? (mediaList2[0]['original_url'])
                      : "https://static.thenounproject.com/png/741653-200.png";
                  subcatid.add(subCategory['id']);
                  subcatlabel.add(subCategory['label_fr'].toString());
                  subcatlabelEN.add(subCategory['label_en'].toString());
                  subcatlabelAR.add(subCategory['label_ar'].toString());
                  subcatimg.add(avatarUrl2);
                  subcatselected.add(false);
                });
              }
              List<dynamic> mediaList = category['media'] as List<dynamic>;
              print(mediaList);
              String avatarUrl = mediaList.isNotEmpty
                  ? (mediaList[0]['original_url'])
                  : "https://static.thenounproject.com/png/741653-200.png";
              print(avatarUrl);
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
              isLoading = false;
            });

            currentPage++;
          } else {
            setState(() {
              isLoading = false;
            });
            print('Error: Invalid response structure');
          }
        } else {
          setState(() {
            isLoading = false;
          });
          print('Error: ${response.statusCode}');
        }
      } while (currentPage <= maxpages); // Loop until all pages are fetched
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      print('Error: $error');
    }
    setState(() {
      isLoading = false;
    });
  }

  bool filterAll = true;
  bool filterCategory1 = false;
  bool filterCategory2 = false;
  bool filterCategory3 = false;
  bool filterCategory4 = false;
  bool filterCategory5 = false;
  bool filterCategory6 = false;
  bool filterCategory7 = false;
  double minPrice = 0;
  double maxPrice = 10000;
  String selectedCategory = 'All';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    List<Category> filteredCardDataList = allCategories
        .where((cardData) =>
            cardData.label.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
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
              icon: Icon(Icons.filter_list, color: Colors.transparent),
              onPressed: () {
                //   _showFilterDialog();
              },
            ),
          ],
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        drawer: CustomDrawer(
          currentPage: 4,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            Container(
                width: double.infinity,
                padding:
                    EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 16),
                decoration: BoxDecoration(),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        translate(
                            'Parcourir les catégories', AllArabic, AllEnglish),
                        style: TextStyle(
                          color: Color(0xFF005187),
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                          fontFamily:
                              'YourCustomFont', // Replace with your custom font
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        translate('Parcourir toutes les catégories', AllArabic,
                            AllEnglish),
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14.0,
                          fontFamily:
                              'YourCustomFont', // Replace with your custom font
                        ),
                      ),
                    ])),
            AnimatedSearchField(
              onTextChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Divider(
                thickness: 1,
                color: Color(0xFF005187),
              ),
            ),
            SizedBox(height: 10.0),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: isLoading
                    ? Center(
                        child:
                            CircularProgressIndicator()) // Loading indicator or jumping dots

                    : filteredCardDataList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info,
                                  size: 60,
                                  color:
                                      Color(0xFF005187), // Use your main color
                                ),
                                SizedBox(height: 16),
                                Text(
                                  translate('Aucun élément trouvé', AllArabic,
                                      AllEnglish),
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Color(
                                        0xFF005187), // Use your main color
                                  ),
                                ),
                              ],
                            ),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: ScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: _calculateCrossAxisCount(context),
                              crossAxisSpacing: 8.0,
                              mainAxisSpacing: 8.0,
                              childAspectRatio: 1.3,
                            ),
                            itemCount: filteredCardDataList.length,
                            itemBuilder: (context, index) {
                              return Container(
                                  child: HoverCard(
                                cardData: filteredCardDataList[index],
                              ));
                            },
                          ),
              ),
            ),
          ],
        ));
  }

  int _calculateCrossAxisCount(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = (screenWidth / 150).floor();
    return crossAxisCount;
  }

  Widget buildPriceFilter(
    double minPrice,
    double maxPrice,
    Function(double, double) onPriceRangeChanged,
  ) {
    return Column(
      children: [
        Text(
          translate('Price Range', AllArabic, AllEnglish),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF005187),
          ),
        ),
        RangeSlider(
          values: RangeValues(minPrice, maxPrice),
          min: 0, activeColor: Color(0xFF005187),
          max: 10000, // Adjust the max value based on your price range
          onChanged: (RangeValues values) {
            onPriceRangeChanged(values.start, values.end);
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
                '${translate('Min Price', AllArabic, AllEnglish)}: ${minPrice.toStringAsFixed(2)} Dh'),
            Text(
                '${translate('Max Price', AllArabic, AllEnglish)}: ${maxPrice.toStringAsFixed(2)} Dh'),
          ],
        ),
      ],
    );
  }
}
