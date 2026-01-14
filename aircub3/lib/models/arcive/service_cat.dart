/*import 'dart:convert';

import 'package:aircub3/models/Client/card.dart';
import 'package:aircub3/models/Client/card_data.dart';
import 'package:aircub3/models/Client/new_service_card.dart';
import 'package:aircub3/models/Client/search_field.dart';
import 'package:aircub3/models/Client/service_card.dart';
import 'package:aircub3/models/Client/services.dart';
import 'package:aircub3/models/Client/unclikckabale_hovercard.dart';
import 'package:aircub3/screens/drawer.dart';
import 'package:aircub3/transition/drawer_tr.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/Client/categories.dart';
import '../transition/drawer_tr.dart';

class service_with_cat extends StatefulWidget {
  String type;
  service_with_cat({required this.type});

  @override
  _service_with_catState createState() => _service_with_catState();
}

class _service_with_catState extends State<service_with_cat> {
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

  List<Product> products = [];
  bool bool_service = true;
  String demoimg =
      "https://siteaircub.devtitechnologie.pro/assets/no-image-pHRFWSog.png";
  String? selectedOption;
  List<Category> cardDataList = [];
  bool cetegori = true;

  Future<void> getServices() async {
    try {
      final response =
          await http.get(Uri.parse('https://app.aircub.ma/api/Prestations'));

      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['data'] != null) {
          List<dynamic> services = data['data'];

          products = services.map((service) {
            List<dynamic> mediaList = service['media'] as List<dynamic>;

            String mainImage =
                mediaList.isNotEmpty ? mediaList[0]['original_url'] : '';

            double stars = (service['avis_avg_rate'] != null)
                ? double.parse(service['avis_avg_rate'])
                : 0.0;
            print("executed");
            int categoryId = service['categorie']['id'];
            List<int> subcategoryIds =
                (service['subcategories'] as List<dynamic>)
                    .map<int>((subcategory) => subcategory['id'] as int)
                    .toList();

            print("executed   " +
                categoryId.toString() +
                "   " +
                subcategoryIds.toString());
            return Product(
              catid: categoryId, sub_id: subcategoryIds,
              seller_id: service['prestataire']['id'].toString(),
              description: service['description'],
              cat: service['categorie']['label_fr'].toString(),
              catAR: service['categorie']['label_ar'].toString(),
              catEN: service['categorie']['label_en'].toString(),
              id: service['id'],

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
            bool_service = false;
          });
        } else {
          print('Error: Invalid response structure');
          setState(() {
            bool_service = false;
          });
        }
      } else {
        print('Error: ${response.statusCode}');
        setState(() {
          bool_service = false;
        });
      }
    } catch (error) {
      print('Error: $error');
      setState(() {
        bool_service = false;
      });
    }
    // setState(() {});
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
              List<dynamic> mediaList = category['media'] as List<dynamic>;
              print(mediaList);
              String avatarUrl = mediaList.isNotEmpty
                  ? (mediaList[0]['original_url'])
                  : "https://static.thenounproject.com/png/741653-200.png";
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
                  List<dynamic> mediaList2 = category['media'] as List<dynamic>;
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
              cetegori = false;

              cardDataList.addAll(cat);
            });

            currentPage++;
          } else {
            setState(() {
              cetegori = false;
            });
            print('Error: Invalid response structure');
          }
        } else {
          setState(() {
            cetegori = false;
          });
          print('Error: ${response.statusCode}');
        }
      } while (currentPage <= maxpages); // Loop until all pages are fetched
    } catch (error) {
      setState(() {
        cetegori = false;
      });
      print('Error: $error');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    getCategories();

    getServices();
  }

  int selectedParentCategoryIndex = -1;
  int selectedsubCategoryIndex = -1;
  int choseParnentCategoryIndex = -1;
  int chosesubCategoryIndex = -1;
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
  String selectedCategory = 'All'; // Default: Show all
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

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
            icon: Icon(Icons.repeat, color: Color(0xFF005187)),
            onPressed: () {
              setState(() {
                selectedParentCategoryIndex = -1;
                selectedsubCategoryIndex = -1;
                choseParnentCategoryIndex = -1;
                chosesubCategoryIndex = -1;
              });
              print(
                  "abcd " + products.length.toString()); //_showFilterDialog();
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: CustomDrawer(
        currentPage: -1,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10),
          /*  Container(
            margin: EdgeInsets.only(left: 16.0), // Added left margin

            width: MediaQuery.of(context).size.width * 0.9,
            child: AutoSizeText(
              'Prestation de X categories ->',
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
            },
          ),*/
          if (cardDataList.isNotEmpty)
            Container(
              margin: EdgeInsets.only(left: 16.0), // Added left margin

              width: MediaQuery.of(context).size.width * 0.9,
              child: AutoSizeText(
                translate("Catégorie parent", AllArabic, AllEnglish),
                maxLines: 2,
                minFontSize: 16,
                style: TextStyle(
                  color: Color(0xFF005187),
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (cardDataList.isNotEmpty)
            cetegori
                ? Center(child: CircularProgressIndicator())
                : cardDataList.length == 0
                    ? Center(
                        child: Text(
                          translate('Aucune donnée disponible', AllArabic,
                              AllEnglish),
                        ),
                      )
                    : Container(
                        height: 120.0,
                        padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: cardDataList.length,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                print("i m clicked");
                                setState(() {
                                  selectedParentCategoryIndex = index;
                                  choseParnentCategoryIndex =
                                      cardDataList[index].id;
                                  chosesubCategoryIndex = -1;
                                });
                              },
                              child: Container(
                                width: 150,
                                child: Unclickable_HoverCard(
                                    isSelected:
                                        index == selectedParentCategoryIndex,
                                    cardData: cardDataList[index]),
                              ),
                            );
                          },
                        ),
                      ),
          /* if (selectedParentCategoryIndex != -1)
            AnimatedOpacity(
              opacity: selectedParentCategoryIndex != -1 ? 1.0 : 0.0,
              duration: Duration(milliseconds: 500),
              child: Visibility(
                visible: selectedParentCategoryIndex != -1,
                child: Container(
                  margin: EdgeInsets.only(left: 16.0),
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: AutoSizeText(
                    translate("SubCatégorie", AllArabic, AllEnglish),
                    maxLines: 2,
                    minFontSize: 16,
                    style: TextStyle(
                      color: Color(0xFF005187),
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          if (selectedParentCategoryIndex != -1)
            selectedParentCategoryIndex != -1
                ? cetegori
                    ? Center(child: CircularProgressIndicator())
                    : cardDataList[selectedParentCategoryIndex].subcatid.isEmpty
                        ? Center(
                            child: Text(
                            translate('No subcategories available', AllArabic,
                                AllEnglish),
                          ))
                        : Container(
                            height: 120.0,
                            padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount:
                                  cardDataList[selectedParentCategoryIndex]
                                      .subcatid
                                      .length,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () {
                                    print("Subcategory clicked");
                                    setState(() {
                                      selectedsubCategoryIndex = -1;
                                      chosesubCategoryIndex = cardDataList[
                                              selectedParentCategoryIndex]
                                          .subcatid[index];
                                    });
                                  },
                                  child: Container(
                                      width: 150,
                                      child: Unclickable_HoverCard(
                                        isSelected:
                                            index == selectedsubCategoryIndex,
                                        cardData: Category(
                                          labelAR: cardDataList[
                                                  selectedParentCategoryIndex]
                                              .labelAR[index],
                                          labelEN: cardDataList[
                                                  selectedParentCategoryIndex]
                                              .labelEN[index],
                                          subcatlabelAR: [],
                                          subcatlabelEN: [],
                                          subcatimg: [],
                                          subcatlabel: [],
                                          subcatselected: [],
                                          id: cardDataList[
                                                  selectedParentCategoryIndex]
                                              .subcatid[index],
                                          label: cardDataList[
                                                  selectedParentCategoryIndex]
                                              .subcatlabel[index],
                                          img: cardDataList[
                                                  selectedParentCategoryIndex]
                                              .subcatimg[index],
                                          selected: cardDataList[
                                                  selectedParentCategoryIndex]
                                              .subcatselected[index],
                                          subcatid: [],
                                        ),
                                      )),
                                );
                              },
                            ),
                          )
                : SizedBox(),*/
          Divider(),
          bool_service
              ? Center(child: CircularProgressIndicator())
              : filterProductsByCategoryOrSubcategory(products,
                              choseParnentCategoryIndex, chosesubCategoryIndex)
                          .length ==
                      0
                  ? Center(
                      child: Column(
                      children: [
                        SizedBox(
                          height: 40,
                        ),
                        Text(
                          translate(
                              'No services available', AllArabic, AllEnglish),
                        ),
                      ],
                    ))
                  : Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: GridView.builder(
                          shrinkWrap: true,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _calculateCrossAxisCount(context),
                            crossAxisSpacing: 8.0,
                            mainAxisSpacing: 8.0,
                            childAspectRatio: 0.9,
                            mainAxisExtent: 200,
                          ),
                          itemCount: filterProductsByCategoryOrSubcategory(
                                  products,
                                  choseParnentCategoryIndex,
                                  chosesubCategoryIndex)
                              .length,
                          itemBuilder: (context, index) {
                            return NewServiceCard(
                                product: filterProductsByCategoryOrSubcategory(
                                    products,
                                    choseParnentCategoryIndex,
                                    chosesubCategoryIndex)[index]);
                          },
                        ),
                      ),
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
        borderRadius: BorderRadius.circular(25.0),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: Container(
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
                      Wrap(
                        spacing: 16.0, // Horizontal space between options
                        runSpacing: 16.0, // Vertical space between rows
                        children: [
                          _buildFilterOption('All', filterAll, (value) {
                            setState(() {
                              filterAll = value ?? false;
                              if (filterAll) {
                                // Check all other options if 'All' is selected
                                filterCategory1 = filterCategory2 =
                                    filterCategory3 = filterCategory4 =
                                        filterCategory5 = filterCategory6 =
                                            filterCategory7 = filterAll;
                              } else {
                                // Uncheck 'All' if any individual category is unchecked
                                filterAll = filterCategory1 &&
                                    filterCategory2 &&
                                    filterCategory3 &&
                                    filterCategory4 &&
                                    filterCategory5 &&
                                    filterCategory6 &&
                                    filterCategory7;
                              }
                            });
                          }),
                          _buildFilterOption('Category 1', filterCategory1,
                              (value) {
                            setState(() {
                              filterCategory1 = value ?? false;
                              filterCategory1 = value ?? false;
                              filterAll = filterCategory1 &&
                                  filterCategory2 &&
                                  filterCategory3 &&
                                  filterCategory4 &&
                                  filterCategory5 &&
                                  filterCategory6 &&
                                  filterCategory7;
                            });
                          }),
                          _buildFilterOption('Category 2', filterCategory2,
                              (value) {
                            setState(() {
                              filterCategory2 = value ?? false;
                              filterCategory1 = value ?? false;
                              filterAll = filterCategory1 &&
                                  filterCategory2 &&
                                  filterCategory3 &&
                                  filterCategory4 &&
                                  filterCategory5 &&
                                  filterCategory6 &&
                                  filterCategory7;
                            });
                          }),
                          _buildFilterOption('Category 3', filterCategory3,
                              (value) {
                            setState(() {
                              filterCategory3 = value ?? false;
                              filterCategory1 = value ?? false;
                              filterAll = filterCategory1 &&
                                  filterCategory2 &&
                                  filterCategory3 &&
                                  filterCategory4 &&
                                  filterCategory5 &&
                                  filterCategory6 &&
                                  filterCategory7;
                            });
                          }),
                          _buildFilterOption('Category 4', filterCategory4,
                              (value) {
                            setState(() {
                              filterCategory4 = value ?? false;
                              filterCategory1 = value ?? false;
                              filterAll = filterCategory1 &&
                                  filterCategory2 &&
                                  filterCategory3 &&
                                  filterCategory4 &&
                                  filterCategory5 &&
                                  filterCategory6 &&
                                  filterCategory7;
                            });
                          }),
                          _buildFilterOption('Category 5', filterCategory5,
                              (value) {
                            setState(() {
                              filterCategory5 = value ?? false;
                              filterCategory1 = value ?? false;
                              filterAll = filterCategory1 &&
                                  filterCategory2 &&
                                  filterCategory3 &&
                                  filterCategory4 &&
                                  filterCategory5 &&
                                  filterCategory6 &&
                                  filterCategory7;
                            });
                          }),
                          /* _buildFilterOption('Category 6', filterCategory6,
                          (value) {
                        setState(() {
                          filterCategory6 = value ?? false;
                          filterCategory1 = value ?? false;
                          filterAll = filterCategory1 &&
                              filterCategory2 &&
                              filterCategory3 &&
                              filterCategory4 &&
                              filterCategory5 &&
                              filterCategory6 &&
                              filterCategory7;
                        });
                      }),
                      _buildFilterOption('Category 7', filterCategory7,
                          (value) {
                        setState(() {
                          filterCategory7 = value ?? false;
                          filterCategory1 = value ?? false;
                          filterAll = filterCategory1 &&
                              filterCategory2 &&
                              filterCategory3 &&
                              filterCategory4 &&
                              filterCategory5 &&
                              filterCategory6 &&
                              filterCategory7;
                        });
                      }),*/
                        ],
                      ),
                      SizedBox(height: 16),
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            // Add your filter logic here
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            primary: Color(0xFF005187),
                            padding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                          child: Text(
                            'Apply Filters',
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

  List<Product> filterProductsByCategoryOrSubcategory(
      List<Product> allProducts, int? categoryId, int? subcategoryId) {
    print('cat : ' + categoryId.toString());
    print('subcat : ' + subcategoryId.toString());
    if (categoryId != -1 && subcategoryId != -1) {
      // Filter by both category and subcategory
      return allProducts.where((product) {
        return product.catid == categoryId &&
            product.sub_id.contains(subcategoryId);
      }).toList();
    } else if (categoryId != -1) {
      print('salam' + categoryId.toString());
      return allProducts.where((product) {
        print(product.catid);
        return product.catid == categoryId;
      }).toList();
    } else {
      // No filtering, return all products
      return List<Product>.from(allProducts);
    }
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
}
*/