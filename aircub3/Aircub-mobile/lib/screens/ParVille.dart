import 'dart:convert';

import 'package:aircub/models/Client/card.dart';
import 'package:aircub/models/Client/new_service_card.dart';
import 'package:aircub/models/Client/search_field.dart';
import 'package:aircub/models/Client/service_card.dart';
import 'package:aircub/models/Client/services.dart';
import 'package:aircub/models/Client/unclikckabale_hovercard.dart';
import 'package:aircub/models/new_client/AllPrestataireMap.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/Client/Prestatire_card.dart';
import '../models/Client/categories.dart';
import '../models/Client/city.dart';
import '../models/Client/unckliabale_city.dart';
import '../models/prestatire.dart';
import '../transition/drawer_tr.dart';

class ParVille extends StatefulWidget {
  final int id;

  ParVille({required this.id});

  @override
  _ParVilleState createState() => _ParVilleState();
}

class _ParVilleState extends State<ParVille> {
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

  bool first_loading = false;
  Future<void> getPrestataires() async {
    int page = 1; // Start with the first page
    if (first_loading == false) {
      setState(() {
        first_loading = true;
        isLoading = true;
        FriltreddemoPrestataires = [];
      });
      do {
        try {
          final response = await http.get(
            Uri.parse('https://app.aircub.ma/api/Prestataire?page=$page'),
          );

          if (response.statusCode == 200 || response.statusCode == 201) {
            Map<String, dynamic> data = json.decode(response.body);

            if (data['data'] != null) {
              List<dynamic> prestatairesData = data['data'];

              FriltreddemoPrestataires.addAll(
                  prestatairesData.map((prestataire) {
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
                if (prestataire['coordinates'] != null) {
                  Map<String, dynamic> coordinates =
                      jsonDecode(prestataire['coordinates']);

                  if (coordinates['latitude'] != null &&
                      coordinates['longitude'] != null) {
                    latitude = double.parse(coordinates['latitude']);
                    longitude = double.parse(coordinates['longitude']);
                  }
                }
                return Prestataire(
                  description: prestataire['description'].toString(),
                  Adress: prestataire['adresse'].toString(),
                  lat: latitude,
                  lont: longitude,
                  title: prestataire['title'].toString(),
                  cat: prestataire['specialite'] != null &&
                          prestataire['specialite']['label_fr'].toString() !=
                              null
                      ? prestataire['specialite']['label_fr']
                          .toString()
                          .toString()
                      : 'N/A',
                  catAR: prestataire['specialite'] != null &&
                          prestataire['specialite']['label_ar'].toString() !=
                              null
                      ? prestataire['specialite']['label_ar']
                          .toString()
                          .toString()
                      : 'N/A',
                  catEN: prestataire['specialite'] != null &&
                          prestataire['specialite']['label_en'].toString() !=
                              null
                      ? prestataire['specialite']['label_en']
                          .toString()
                          .toString()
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
                  name:
                      "${prestataire['firstname']} ${prestataire['lastname']}",
                  avatarUrl: avatarUrl,
                  rating: 0.0,
                  numberOfReviews: 0,
                  isAvailable: prestataire['availability'].toString() != "null"
                      ? prestataire['availability'].toString()
                      : "",
                );
              }).toList());
              setState(() {
                isLoading = false;
                first_loading = false;

                demoPrestataires = FriltreddemoPrestataires;
                FriltreddemoPrestataires;

                print("i m called");
              });
              page++;
            } else {
              setState(() {
                first_loading = false;

                isLoading = false;
              });
              break;
            }
          } else {
            setState(() {
              first_loading = false;

              isLoading = false;
            });
            print('Error 2 : ${response.statusCode}');
            break; // Stop the loop in case of an error
          }
        } catch (error) {
          setState(() {
            first_loading = false;

            isLoading = false;
          });
          print('Error 1 : $error');
          break; // Stop the loop in case of an error
        }
      } while (page < 3);
      setState(() {
        first_loading = false;

        isLoading = false;
      });
    }
  }

  List<Prestataire> demoPrestataires = [];
  List<Prestataire> FriltreddemoPrestataires = [];
  bool isLoading = true;

  List<Product> products = [];
  bool bool_service = true;
  String demoimg =
      "https://siteaircub.devtitechnologie.pro/assets/no-image-pHRFWSog.png";
  String? selectedOption;

  /*Future<void> getServices() async {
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
    setState(() {
      bool_service = false;
    });
  }*/

  Future<void> getServicesByVille(String id) async {
    print(id);
    print("i m also " + isLoading.toString());
    int page = 1; // Start with the first page
    if (isLoading == true) {
      do {
        setState(() {
          isLoading = true;
          FriltreddemoPrestataires = [];
        });
        try {
          final response = await http.get(Uri.parse(
              'https://app.aircub.ma/api/Prestataire_Ville?ville=${id}'));
          print(response.body);
          if (response.statusCode == 200 || response.statusCode == 201) {
            Map<String, dynamic> data = json.decode(response.body);

            if (data['data'] != null) {
              List<dynamic> prestatairesData = data['data'];

              FriltreddemoPrestataires.addAll(
                  prestatairesData.map((prestataire) {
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
                if (prestataire['coordinates'] != null) {
                  Map<String, dynamic> coordinates =
                      jsonDecode(prestataire['coordinates']);

                  if (coordinates['latitude'] != null &&
                      coordinates['longitude'] != null) {
                    latitude = double.parse(coordinates['latitude']);
                    longitude = double.parse(coordinates['longitude']);
                  }
                }
                return Prestataire(
                  description: prestataire['description'].toString(),
                  Adress: prestataire['adresse'].toString(),
                  lat: latitude,
                  lont: longitude,
                  title: prestataire['title'].toString(),
                  cat: prestataire['specialite'] != null &&
                          prestataire['specialite']['label_fr'].toString() !=
                              null
                      ? prestataire['specialite']['label_fr']
                          .toString()
                          .toString()
                      : 'N/A',
                  catAR: prestataire['specialite'] != null &&
                          prestataire['specialite']['label_ar'].toString() !=
                              null
                      ? prestataire['specialite']['label_ar']
                          .toString()
                          .toString()
                      : 'N/A',
                  catEN: prestataire['specialite'] != null &&
                          prestataire['specialite']['label_en'].toString() !=
                              null
                      ? prestataire['specialite']['label_en']
                          .toString()
                          .toString()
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
                  name:
                      "${prestataire['firstname']} ${prestataire['lastname']}",
                  avatarUrl: avatarUrl,
                  rating: 0.0,
                  numberOfReviews: 0,
                  isAvailable: prestataire['availability'].toString() != "null"
                      ? prestataire['availability'].toString()
                      : "",
                );
              }).toList());
              setState(() {
                isLoading = false;
                FriltreddemoPrestataires;
                demoPrestataires = FriltreddemoPrestataires;
                print("i m called");
              });
              page++;
            } else {
              setState(() {
                isLoading = false;
              });
              break;
            }
          } else {
            setState(() {
              isLoading = false;
            });
            print('Error 2 : ${response.statusCode}');
            break; // Stop the loop in case of an error
          }
        } catch (error) {
          setState(() {
            isLoading = false;
          });
          print('Error 1 : $error');
          break; // Stop the loop in case of an error
        }
      } while (page < 3);
      setState(() {
        isLoading = false;
      });
    }
  }

  List<City> moroccanCities = [];
  bool ciiities = true;

  Future<void> getCities() async {
    try {
      final response = await http.get(
        Uri.parse('https://app.aircub.ma/api/cities'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> cityData = json.decode(response.body);

        List<City> cities = cityData.map((data) {
          List<dynamic> mediaList = data['media'] as List<dynamic>;
          String avatarUrl =
              "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png";
          for (var media in mediaList) {
            if (media['collection_name'] == 'profile') {
              avatarUrl = media['original_url'];
              break;
            }
          }
          return City(
            id: data['id'],
            name: data['label_fr'].toString(),
            nameAR: data['label_ar'].toString(),
            nameEN: data['label_en'].toString(),
            imageUrl: avatarUrl,
          );
        }).toList();
        setState(() {
          moroccanCities = cities;
          ciiities = false;
        });
      } else {
        print('Error 6: ${response.statusCode}');
        setState(() {
          ciiities = false;
        });
      }
    } catch (error) {
      print('Error 7: $error');
      setState(() {
        ciiities = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    getCities();
    getServicesByVille(widget.id.toString());
    //getPrestataires();
    // getServices();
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
              getPrestataires();
              print(
                  "abcd " + products.length.toString()); //_showFilterDialog();
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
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
          if (moroccanCities.isNotEmpty)
            Container(
              margin: EdgeInsets.only(left: 16.0), // Added left margin

              width: MediaQuery.of(context).size.width * 0.9,
              child: AutoSizeText(
                translate("Tout les villes", AllArabic, AllEnglish),
                maxLines: 2,
                minFontSize: 16,
                style: TextStyle(
                  color: Color(0xFF005187),
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (moroccanCities.isNotEmpty)
            ciiities
                ? Center(child: CircularProgressIndicator())
                : moroccanCities.length == 0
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
                          itemCount: moroccanCities.length,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () {
                                print("clicked");
                                setState(() {
                                  products = [];
                                  isLoading = true;
                                });
                                getServicesByVille(
                                    moroccanCities[index].id.toString());
                              },
                              child: Container(
                                width: 150,
                                child: unckliabale_city(
                                    isSelected:
                                        index == selectedParentCategoryIndex,
                                    city: moroccanCities[index]),
                              ),
                            );
                          },
                        ),
                      ),
          Divider(),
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
          mainAxisExtent: 130,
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

/*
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
*/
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
/// ${ translate( '${ translate( '${ translate( 'Max Price',AllArabic, AllEnglish)}',AllArabic, AllEnglish)}',AllArabic, AllEnglish)}