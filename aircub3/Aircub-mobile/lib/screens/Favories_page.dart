import 'dart:convert';

import 'package:aircub/models/Client/Prestatire_card.dart';
import 'package:aircub/models/new_client/AllPrestataireMap.dart';
import 'package:aircub/models/prestatire.dart';
import 'package:aircub/models/Client/search_field.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/Client/categories.dart';

class Favories_page extends StatefulWidget {
  final String? id;

  Favories_page({required this.id});

  @override
  _Favories_pageState createState() => _Favories_pageState();
}

class _Favories_pageState extends State<Favories_page> {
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

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchText = '';
  List<Prestataire> demoPrestataires = [];
  List<Prestataire> FriltreddemoPrestataires = [];
  bool isLoading = true;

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
  List<Category> allCategories = [];
  String selectedCategory = 'All';
  Future<void> getPrestataires() async {
    int page = 1; // Start with the first page
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    do {
      try {
        final response = await http.get(
          Uri.parse('https://app.aircub.ma/api/favoris?page=$page'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': '$authToken',
          },
        );
        print(response.body);
        if (response.statusCode == 200 || response.statusCode == 201) {
          Map<String, dynamic> data = json.decode(response.body);

          if (data["favorited_prestations"]['data'] != null) {
            List<dynamic> prestatairesData =
                data["favorited_prestations"]['data'];

            FriltreddemoPrestataires.addAll(prestatairesData.map((prestataire) {
              List<dynamic> mediaList = prestataire['media'] as List<dynamic>;
              print(mediaList);
              String avatarUrl =
                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
              for (var media in mediaList) {
                if (media['collection_name'] == 'profile') {
                  avatarUrl = media['original_url'];
                  break;
                }
              }
              double latitude = 0;
              double longitude = 0;
              if (data['coordinates'] != null) {
                Map<String, dynamic> coordinates =
                    jsonDecode(data['coordinates']);

                if (coordinates['latitude'] != null &&
                    coordinates['longitude'] != null) {
                  latitude = double.parse(coordinates['latitude']);
                  longitude = double.parse(coordinates['longitude']);
                }
              }
              print(prestataire['id'].toString());
              return Prestataire(
                description: prestataire['description'].toString(),
                Adress: prestataire['adresse'].toString(),
                lat: latitude,
                lont: longitude,
                title: prestataire['title'].toString(),
                cat: prestataire['specialite'] != null &&
                        prestataire['specialite']['label_fr'].toString() != null
                    ? prestataire['specialite']['label_fr'].toString()
                    : 'N/A',
                catAR: prestataire['specialite'] != null &&
                        prestataire['specialite']['label_ar'].toString() != null
                    ? prestataire['specialite']['label_ar'].toString()
                    : 'N/A',
                catEN: prestataire['specialite'] != null &&
                        prestataire['specialite']['label_en'].toString() != null
                    ? prestataire['specialite']['label_en'].toString()
                    : 'N/A',
                city: prestataire['ville'] != null &&
                        prestataire['ville']['label_fr'].toString() != null
                    ? prestataire['ville']['label_fr'].toString().toString()
                    : 'N/A',
                cityAR: prestataire['ville'] != null &&
                        prestataire['ville']['label_ar'].toString() != null
                    ? prestataire['ville']['label_ar'].toString().toString()
                    : 'N/A',
                cityEN: prestataire['ville'] != null &&
                        prestataire['ville']['label_en'].toString() != null
                    ? prestataire['ville']['label_en'].toString().toString()
                    : 'N/A',
                diponiilite: prestataire['availability'].toString() != "null"
                    ? prestataire['availability'].toString()
                    : "",
                job: prestataire['metier'] != null &&
                        prestataire['metier']['label_fr'].toString() != null
                    ? prestataire['metier']['label_fr'].toString().toString()
                    : 'N/A',
                jobAR: prestataire['metier'] != null &&
                        prestataire['metier']['label_ar'].toString() != null
                    ? prestataire['metier']['label_ar'].toString().toString()
                    : 'N/A',
                jobEN: prestataire['metier'] != null &&
                        prestataire['metier']['label_en'].toString() != null
                    ? prestataire['metier']['label_en'].toString().toString()
                    : 'N/A',
                job_icon: avatarUrl,
                id: prestataire['id'].toString(),
                name: "${prestataire['firstname']} ${prestataire['lastname']}",
                avatarUrl: avatarUrl,
                rating: 0.0,
                numberOfReviews: 0,
                isAvailable: prestataire['availability'].toString() != "null"
                    ? prestataire['availability'].toString()
                    : "",
              );
            }).toList());

            isLoading = false;
            demoPrestataires = FriltreddemoPrestataires;
            print("i m called");

            page++;
          } else {
            setState(() {
              isLoading = false;
            });
            break;
          }
        } else {
          isLoading = false;
          print('Error 2 : ${response.statusCode}');
          break; // Stop the loop in case of an error
        }
      } catch (error) {
        isLoading = false;
        print('Error 1 : $error');
        break; // Stop the loop in case of an error
      }
    } while (page < 3);
    await getCategories();
    if (widget.id != null) {
      List<String> selectedCategories = [widget.id!];
      FriltreddemoPrestataires = demoPrestataires;

      FriltreddemoPrestataires = FriltreddemoPrestataires.where((prestataire) {
        if (selectedCategories.isNotEmpty) {
          // Check if any selected category is present in prestataire.cat
          return selectedCategories
              .any((category) => prestataire.cat.contains(category));
        } else {
          return true;
        }
      }).toList();
    }
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    getPrestataires();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AllPrestataireMap()),
          );
        },
        backgroundColor: Color(0xFF005187),
        child: Icon(Icons.map),
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Set the main color to blue
        elevation: 0,
        title: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Adjust the spacing as needed
              Text(
                translate('Mes favoris', AllArabic, AllEnglish),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF005187),
                ),
              ),
            ],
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
              //  _showFilterDialog();
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawer(currentPage: 15),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /*  SizedBox(height: 10),
          Container(
            margin: EdgeInsets.only(left: 16.0), // Added left margin

            width: MediaQuery.of(context).size.width * 0.9,
            child: AutoSizeText(
              translate('Explore 400+ prestataires', AllArabic, AllEnglish) +
                  " ->",
              maxLines: 2,
              minFontSize: 16,
              style: TextStyle(
                color: Color(0xFF005187),
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          AnimatedSearchField(
            onTextChanged: (value) {
              // Handle the typed text here
              print("Typed text: $value");

              print(demoPrestataires.length);
              setState(() {
                _searchText = value;
                FriltreddemoPrestataires = demoPrestataires
                    .where((prestataire) => prestataire.name
                        .toLowerCase()
                        .contains(value.toLowerCase()))
                    .toList();
              });
            },
          ),*/
          Expanded(
            child: Padding(
                padding: const EdgeInsets.all(16.0), child: listbuilder()),
          ),
        ],
      ),
    );
  }

  int _calculateCrossAxisCount(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = (screenWidth / 150).floor();
    return crossAxisCount;
  }

  listbuilder() {
    if (isLoading) {
      return Center(
          child:
              CircularProgressIndicator()); // Loading indicator or jumping dots
    } else if (FriltreddemoPrestataires.isEmpty) {
      return Center(
        child: Text(
          translate('Aucune donnée disponible', AllArabic, AllEnglish),
        ),
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _calculateCrossAxisCount(context),
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
          childAspectRatio: 1.3,
          mainAxisExtent: 138,
        ),
        itemCount: FriltreddemoPrestataires.length,
        itemBuilder: (context, index) {
          return Prestatire_card(
            prestataire: FriltreddemoPrestataires[index],
          );
        },
      );
    }
  }

  change() {
    setState(() {});
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25.0),
          topRight: Radius.circular(25.0),
        ),
      ),
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.4,
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Text(
                        translate('Filters', AllArabic, AllEnglish),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF005187),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 16.0,
                          runSpacing: 16.0,
                          children: [
                            _buildFilterOption('All', filterAll, (value) {
                              setState(() {
                                filterAll = value ?? false;
                                if (filterAll) {
                                  allCategories.forEach((category) {
                                    category.selected = true;
                                  });
                                } else {
                                  allCategories.forEach((category) {
                                    category.selected = false;
                                  });
                                }
                              });
                            }),
                            for (Category category in allCategories)
                              _buildFilterOption(
                                  category.label, category.selected, (value) {
                                setState(() {
                                  category.selected = value ?? false;
                                  filterAll = allCategories.every(
                                      (category) => category.selected == true);
                                });
                              }),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          List<String> selectedCategories = [];
                          FriltreddemoPrestataires = demoPrestataires;
                          for (Category category in allCategories) {
                            if (category.selected) {
                              selectedCategories.add(category.label);
                            }
                          }
                          print(demoPrestataires.length);
                          FriltreddemoPrestataires = demoPrestataires
                              .where((prestataire) => prestataire.name
                                  .toLowerCase()
                                  .contains(_searchText.toLowerCase()))
                              .toList();
                          if (!filterAll) {
                            FriltreddemoPrestataires =
                                FriltreddemoPrestataires.where((prestataire) {
                              if (selectedCategories.isNotEmpty) {
                                // Check if any selected category is present in prestataire.cat
                                return selectedCategories.any((category) =>
                                    prestataire.cat.contains(category));
                              } else {
                                return true;
                              }
                            }).toList();
                          }

                          print(FriltreddemoPrestataires.length);

                          print('Selected Categories: $selectedCategories');
                          change();
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          primary: Color(0xFF005187),
                          padding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        child: Text(
                          translate('Apply Filters', AllArabic, AllEnglish),
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterOption(
      String option, bool value, void Function(bool?) onChanged) {
    return InkWell(
      onTap: () {
        onChanged(!value);
      },
      child: Container(
        width: MediaQuery.of(context).size.width * 0.4,
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Color(0xFF005187), width: 2),
          color: value ? Color(0xFF005187) : Colors.white,
          /*  boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],*/
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: MediaQuery.of(context).size.width * 0.4 - 60,
                child: AutoSizeText(
                  option,
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 16, color: value ? Colors.white : Colors.black),
                )),
            Container(
              height: 20,
              child: Checkbox(
                value: value, checkColor: Color(0xFF005187),
                onChanged: onChanged,
                activeColor: Colors.white, // Change the checkbox color
              ),
            )
          ],
        ),
      ),
    );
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

              return Category(
                  labelEN: category['label_en'].toString(),
                  labelAR: category['label_ar'].toString(),
                  id: category['id'],
                  label: category['label_fr'].toString(),
                  img:
                      "https://www.visitmorocco.com/sites/default/files/styles/thumbnail_destination_background_top5/public/thumbnails/image/la-mosquee-hassan-ii-au-coucher-du-soleil-a-casablanca-maroc.jpg",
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
            });

            currentPage++;
          } else {
            print('Error: Invalid response structure');
          }
        } else {
          print('Error: ${response.statusCode}');
        }
      } while (currentPage <= maxpages); // Loop until all pages are fetched
    } catch (error) {
      print('Error: $error');
    }
  }
}
