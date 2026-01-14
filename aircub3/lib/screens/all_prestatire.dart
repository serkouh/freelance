import 'dart:convert';

import 'package:aircub3/models/Client/new_service_card.dart';
import 'package:aircub3/models/Client/search_field.dart';
import 'package:aircub3/models/Client/service_card.dart';
import 'package:aircub3/models/Client/services.dart';
import 'package:aircub3/screens/drawer.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/Client/categories.dart';
import '../transition/drawer_tr.dart';

class AllPrestataire extends StatefulWidget {
  @override
  _AllPrestataireState createState() => _AllPrestataireState();
}

class _AllPrestataireState extends State<AllPrestataire> {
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

  List<Category> allCategories = [];

  List<Product> products = [
    // Add more demo products as needed
  ];
  List<Product> Filtredproducts = [
    // Add more demo products as needed
  ];
  String demoimg =
      "https://siteaircub.devtitechnologie.pro/assets/no-image-pHRFWSog.png";
  String? selectedOption;

  Future<void> getServices() async {
    try {
      final response =
          await http.get(Uri.parse('https://app.aircub.ma/api/Prestations'));

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['data'] != null) {
          List<dynamic> services = data['data'];

          products = services.map((service) {
            print("i m here");
            List<dynamic> mediaList = service['media'] as List<dynamic>;

            String mainImage =
                mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

            double stars = (service['avis_avg_rate'] != null)
                ? double.parse(service['avis_avg_rate'])
                : 0.0;

            int categoryId = service['categorie']['id'];
            List<int> subcategoryIds =
                (service['subcategories'] as List<dynamic>)
                    .map<int>((subcategory) => subcategory['id'] as int)
                    .toList();

            print("executed");
            return Product(
              catid: categoryId, sub_id: subcategoryIds,
              seller_id: service['prestataire']['id'].toString(),
              id: service['id'],
              cat: service['categorie']['label_fr'].toString(),
              catAR: service['categorie']['label_ar'].toString(),
              catEN: service['categorie']['label_en'].toString(),
              description: service['description'],
              name: service['title'],
              imageUrl: mainImage,
              sellerAvatarUrl:
                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png", // Replace with the actual field name
              sellerName: service['prestataire']
                  ['firstname'], // Replace with the actual field name
              rating: stars,
              offer: service['avantage'] ?? '',
              price: double.parse(service['price'].toString()),
              numberOfReviews: double.parse(service['avis_count'].toString()),
            );
          }).toList();
          setState(() {
            isLoading = false;
            Filtredproducts = products;
          });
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
    } catch (error) {
      setState(() {
        isLoading = false;
      });
      print('Error: $error');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
    getServices();
    getCategories();
  }

  bool filterAll = true;
  bool filterCategory1 = false;
  bool filterCategory2 = false;
  bool filterCategory3 = false;
  bool filterCategory4 = false;
  bool filterCategory5 = false;
  bool filterCategory6 = false;
  String _searchText = '';
  double minPrice = 0;
  double maxPrice = 10000;
  String selectedCategory = 'All'; // Default: Show all
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isLoading = true;

  listbuilder() {
    if (isLoading) {
      return Center(
          child:
              CircularProgressIndicator()); // Loading indicator or jumping dots
    } else if (Filtredproducts.isEmpty) {
      return Center(
        child: Text('Aucune donnée disponible'),
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _calculateCrossAxisCount(context),
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
          childAspectRatio: 0.9,
          mainAxisExtent: 200,
        ),
        itemCount: Filtredproducts.length,
        itemBuilder: (context, index) {
          return NewServiceCard(
            product: Filtredproducts[index],
          );
        },
      );
    }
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
            icon: Icon(Icons.filter_list, color: Color(0xFF005187)),
            onPressed: () {
              _showFilterDialog();
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawer(
        currentPage: 3,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10),
          Container(
            margin: EdgeInsets.only(left: 16.0), // Added left margin

            width: MediaQuery.of(context).size.width * 0.9,
            child: AutoSizeText(
              translate('Explore 2500+ prestations ->', AllArabic, AllEnglish),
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

              // Use the typed text to filter products by name
              setState(() {
                _searchText = value;
                Filtredproducts = products
                    .where((prestataire) => prestataire.description
                        .toLowerCase()
                        .contains(value.toLowerCase()))
                    .toList();
              });
            },
          ),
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
                  height: MediaQuery.of(context).size.height * 0.5,
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      buildPriceFilter(
                        minPrice,
                        maxPrice,
                        (double min, double max) {
                          setState(() {
                            minPrice = min;
                            maxPrice = max;
                          });
                        },
                      ),
                      SizedBox(
                        height: 16,
                      ),
                      Expanded(
                          child: SingleChildScrollView(
                              child: Wrap(
                        spacing: 16.0,
                        runSpacing: 16.0,
                        children: [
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
                                        category.label, category.selected,
                                        (value) {
                                      setState(() {
                                        category.selected = value ?? false;
                                        filterAll = allCategories.every(
                                            (category) =>
                                                category.selected == true);
                                      });
                                    }),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ))),
                      SizedBox(height: 16),
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            List<String> selectedCategories = [];
                            Filtredproducts = products;
                            for (Category category in allCategories) {
                              if (category.selected) {
                                selectedCategories.add(category.label);
                              }
                            }
                            print(products.length);
                            Filtredproducts = products
                                .where((prestataire) => prestataire.description
                                    .toLowerCase()
                                    .contains(_searchText.toLowerCase()))
                                .toList();
                            Filtredproducts = Filtredproducts.where(
                                    (prestataire) => prestataire.description
                                        .toLowerCase()
                                        .contains(_searchText.toLowerCase()))
                                .where((prestataire) =>
                                    prestataire.price >= minPrice &&
                                    prestataire.price <= maxPrice)
                                .toList();
                            if (!filterAll) {
                              Filtredproducts =
                                  Filtredproducts.where((prestataire) {
                                if (selectedCategories.isNotEmpty) {
                                  // Check if any selected category is present in prestataire.cat
                                  return selectedCategories.any((category) =>
                                      prestataire.cat.contains(category));
                                } else {
                                  return true;
                                }
                              }).toList();
                            }

                            print(Filtredproducts.length);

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
                  )),
            );
          },
        );
      },
    );
  }

  change() {
    setState(() {});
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
            Text(
              option,
              style: TextStyle(
                  fontSize: 16, color: value ? Colors.white : Colors.black),
            ),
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
