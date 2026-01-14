import 'dart:convert';

import 'package:aircub/models/Client/Prestatire_card.dart';
import 'package:aircub/models/Client/card.dart';
import 'package:aircub/models/Client/city.dart';
import 'package:aircub/models/Client/citycart.dart';
import 'package:aircub/models/Client/image_section.dart';
import 'package:aircub/models/new_client/list_services.dart';
import 'package:aircub/models/prestatire.dart';
import 'package:aircub/models/Client/prestatire_card_home.dart';
import 'package:aircub/models/Client/service_card.dart';
import 'package:aircub/models/Client/services.dart';
import 'package:aircub/screens/drawer.dart';
import 'package:aircub/screens/login_view.dart';
import 'package:aircub/screens/signUp_view.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/Client/categories.dart';
import '../models/arcive/LogIn.dart';
import '../models/new_client/forum_aircub.dart';

class MyHomePage extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? selectedOption;

  List<Prestataire> demoPrestataires = [];
  List<Category> allCategories = [];
  bool cetegori = true;
  bool bool_service = true;
  bool bool_prestatire = true;
  bool ciiities = true;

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
    getCities();
    // getServices();
    getPrestataires();
    _loadLanguage();
    storeValueInSharedPreferences();
  }

  Future<void> storeValueInSharedPreferences() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('storedValue', 0);
  }

  List<Product> products = [];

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
            int categoryId = service['categorie']['id'];
            List<int> subcategoryIds =
                (service['subcategories'] as List<dynamic>)
                    .map<int>((subcategory) => subcategory['id'] as int)
                    .toList();

            List<dynamic> avatarpres =
                service['prestataire']['media'] as List<dynamic>;
            String avatarUrl = avatarpres.isNotEmpty
                ? (avatarpres[0]['original_url'])
                : "https://static.thenounproject.com/png/741653-200.png";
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
              sellerAvatarUrl: avatarUrl, // Replace with the actual field name
              sellerName: service['prestataire']['firstname'] +
                  " " +
                  service['prestataire']
                      ['lastname'], // Replace with the actual field name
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
        print('Error 1: ${response.statusCode}');
        setState(() {
          bool_service = false;
        });
      }
    } catch (error) {
      print('Error 2: $error');
      setState(() {
        bool_service = false;
      });
    }
    setState(() {
      cetegori = false;
      bool_service = false;
      bool_prestatire = false;
      ciiities = false;
    });
  }

  Future<void> getPrestataires() async {
    try {
      final response = await http
          .get(Uri.parse('https://app.aircub.ma/api/Prestataire?page=1'));
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);

        if (data['data'] != null) {
          List<dynamic> prestatairesData = data['data'];

          demoPrestataires = prestatairesData.map((prestataire) {
            List<dynamic> mediaList = prestataire['media'] as List<dynamic>;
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

              latitude = double.parse(coordinates['latitude'] ?? "0");
              longitude = double.parse(coordinates['longitude'] ?? "0");
            }

            return Prestataire(
              description: prestataire['description'].toString(),
              Adress: prestataire['adresse'].toString(),
              lat: latitude, lont: longitude,
              title: prestataire['title'].toString(),
              cat: prestataire['specialite'] != null &&
                      prestataire['specialite']['label_fr'] != null
                  ? prestataire['specialite']['label_fr'].toString()
                  : 'N/A',
              catAR: prestataire['specialite'] != null &&
                      prestataire['specialite']['label_ar'] != null
                  ? prestataire['specialite']['label_ar'].toString()
                  : 'N/A',
              catEN: prestataire['specialite'] != null &&
                      prestataire['specialite']['label_en'] != null
                  ? prestataire['specialite']['label_en'].toString()
                  : 'N/A',

              city: prestataire['ville'] != null &&
                      prestataire['ville']['label_fr'] != null
                  ? prestataire['ville']['label_fr'].toString()
                  : 'N/A',
              cityAR: prestataire['ville'] != null &&
                      prestataire['ville']['label_ar'] != null
                  ? prestataire['ville']['label_ar'].toString()
                  : 'N/A',
              cityEN: prestataire['ville'] != null &&
                      prestataire['ville']['label_en'] != null
                  ? prestataire['ville']['label_en'].toString()
                  : 'N/A',
              diponiilite:
                  (prestataire['availability_days'] ?? []).length.toString() +
                      "/7",
              job: prestataire['metier'] != null &&
                      prestataire['metier']['label_fr'] != null
                  ? prestataire['metier']['label_fr'].toString()
                  : 'N/A',
              jobAR: prestataire['metier'] != null &&
                      prestataire['metier']['label_ar'] != null
                  ? prestataire['metier']['label_ar'].toString()
                  : 'N/A',
              jobEN: prestataire['metier'] != null &&
                      prestataire['metier']['label_en'] != null
                  ? prestataire['metier']['label_en'].toString()
                  : 'N/A',
              job_icon: avatarUrl,
              id: prestataire['id'].toString(),
              name: "${prestataire['firstname']} ${prestataire['lastname']}",
              avatarUrl: avatarUrl, // Replace with the actual field name
              rating:
                  0.0, // Set the initial value, as it's not provided in the API response
              numberOfReviews:
                  0, // Set the initial value, as it's not provided in the API response
              isAvailable: prestataire['availability'].toString() != "null"
                  ? prestataire['availability'].toString()
                  : "",
            );
          }).toList();
          setState(() {
            bool_prestatire = false;
          });
          print("prestataire : " + demoPrestataires.length.toString());
        } else {
          print('Error 3: Invalid response structure');
          setState(() {
            bool_prestatire = false;
          });
        }
      } else {
        print('Error 4: ${response.statusCode}');
        setState(() {
          bool_prestatire = false;
        });
      }
    } catch (error) {
      print('Error 5: $error');
      setState(() {
        bool_prestatire = false;
      });
    }
    setState(() {
      setState(() {
        cetegori = false;
        bool_service = false;
        bool_prestatire = false;
        ciiities = false;
      });
    });
  }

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
            if (media['collection_name'] == 'ville_image') {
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
        print("cities : " + moroccanCities.length.toString());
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
    setState(() {
      setState(() {
        cetegori = false;
        bool_service = false;
        bool_prestatire = false;
        ciiities = false;
      });
    });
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
            print("categires : " + allCategories.length.toString());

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
      bool_service = false;
      bool_prestatire = false;
      ciiities = false;
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<City> moroccanCities = [];
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          // Prevent the default behavior of navigating back
          return false;
        },
        child: Scaffold(
            key: _scaffoldKey,
            drawer: CustomDrawer(currentPage: 1),
            body: SafeArea(
                child: SingleChildScrollView(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                  SizedBox(
                    height: 10,
                  ),
                  Container(
                    height: MediaQuery.of(context).size.height * 0.33,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          right: selectedLanguage == "Arabic" ? null : 0,
                          left: selectedLanguage == "Arabic" ? 0 : null,
                          bottom: 0,
                          child: Image.asset(
                            "assets/Electrician-bro-SsaM2jF6-removebg-preview.png",
                            fit: BoxFit.fitWidth,
                            width: MediaQuery.of(context).size.width * 0.6,
                          ),
                        ),
                        /*  Container(
                    width: 50,
                    child: Positioned(
                      top: 0.0,
                      right: 0.0,
                      child: Image.asset(
                        "assets/home-hero-bg-layer-5tH8t2jh-removebg-preview.png",
                        color: Color(0xFF005187),
                        fit: BoxFit.cover,
                        width: MediaQuery.of(context).size.width * 0.6,
                      ),
                    ),
                  ),*/
                        Positioned(
                            top: 0,
                            left: selectedLanguage == "Arabic" ? null : 0,
                            right: selectedLanguage == "Arabic" ? 0 : null,
                            bottom: 0,
                            child: Container(
                              padding: EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 50),
                                  Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.5,
                                    child: AutoSizeText(
                                      translate(
                                          'Meilleurs travaux manuels au Maroc',
                                          AllArabic,
                                          AllEnglish),
                                      maxLines: 2,
                                      minFontSize: 16,
                                      style: TextStyle(
                                        color: Color(0xFF005187),
                                        fontSize: 24.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 8.0),
                                  Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.4,
                                    child: Text(
                                      translate(
                                          "Travaillez avec des personnes talentueuses au prix le plus abordable pour tirer le meilleur parti de votre temps et de vos coûts",
                                          AllArabic,
                                          AllEnglish),
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 16.0,
                                      ),
                                      textAlign: TextAlign.left,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        Positioned(
                          top: 10.0,
                          left: 10.0,
                          child: GestureDetector(
                            onTap: () {
                              _scaffoldKey.currentState?.openDrawer();
                            },
                            child: Icon(
                              Icons.menu,
                              size: 30,
                              color: Color(0xFF005187),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 250,
                        //height: 10,
                        child: ElevatedButton(
                          onPressed: () async {
                            SharedPreferences prefs =
                                await SharedPreferences.getInstance();
                            String? localId = prefs.getString('id');
                            if (localId != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        ListBigallCategories()),
                              );
                            } else {
                              notLoggedIn(context, selectedLanguage);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            primary:
                                Color(0xFF005187), // Blue color for the button
                            onPrimary: Colors.white, // White color for the text
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25.0),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 8.0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.add_circle,
                                  color: Colors.white,
                                ), // White color for the search icon
                                SizedBox(width: 8.0),
                                Text(
                                  translate("Demande un service", AllArabic,
                                      AllEnglish),
                                  style: TextStyle(
                                    color: Colors
                                        .white, // White color for the text
                                    fontSize: 16.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )),
                  SizedBox(height: 10.0),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(
                      thickness: 1,
                      color: Color(0xFF005187),
                    ),
                  ),
                  SizedBox(height: 10.0),
                  Container(
                      padding: EdgeInsets.only(
                          top: 0, bottom: 8, right: 16, left: 16),
                      decoration: BoxDecoration(),
                      child: Column(
                          crossAxisAlignment: selectedLanguage == "Arabic"
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: EdgeInsets.only(left: 10.0),
                              child: Text(
                                translate('Nos prestations Catégories',
                                    AllArabic, AllEnglish),
                                style: TextStyle(
                                  color: Color(0xFF005187),
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                  fontFamily:
                                      'YourCustomFont', // Replace with your custom font
                                ),
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Container(
                              margin: EdgeInsets.only(left: 10.0),
                              child: Text(
                                translate(
                                    'Trouvez la prestation qui vous convient',
                                    AllArabic,
                                    AllEnglish),
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14.0,
                                  fontFamily:
                                      'YourCustomFont', // Replace with your custom font
                                ),
                              ),
                            ),
                          ])),
                  /*  Padding(
                padding: EdgeInsets.only(left: 16, right: 5, top: 5, bottom: 5),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: cardDataList
                        .map((cardData) => HoverCard(cardData: cardData))
                        .toList(),
                  ),
                ),
              ),*/
                  Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: cetegori
                          ? Center(child: CircularProgressIndicator())
                          : allCategories.length == 0
                              ? Center(
                                  child: Text(
                                    translate('Aucune donnée disponible',
                                        AllArabic, AllEnglish),
                                  ),
                                )
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: ScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        _calculateCrossAxisCount(context),
                                    crossAxisSpacing: 8.0,
                                    mainAxisSpacing: 8.0,
                                    childAspectRatio: 1.3,
                                  ),
                                  itemCount: allCategories.length,
                                  itemBuilder: (context, index) {
                                    return HoverCard(
                                        cardData: allCategories[
                                            index]); // Hide non-matching items
                                  },
                                )),
                  SizedBox(height: 20.0),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(
                      thickness: 1,
                      color: Color(0xFF005187),
                    ),
                  ),
                  SizedBox(height: 10.0),
                  /*   Container(
                  padding:
                      EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 16),
                  decoration: BoxDecoration(),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            translate('Parcourir Les Services', AllArabic,
                                AllEnglish),
                            style: TextStyle(
                              color: Color(0xFF005187),
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                        SizedBox(height: 8.0),
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            translate('Trouvez le service qui vous convient',
                                AllArabic, AllEnglish),
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14.0,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                      ])),
              Container(
                height: (bool_service || products.length == 0) ? 110 : 235.0,
                padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                child: bool_service
                    ? Center(child: CircularProgressIndicator())
                    : products.length == 0
                        ? Center(
                            child: Text(
                              translate('Aucune donnée disponible', AllArabic,
                                  AllEnglish),
                            ),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.only(right: 8.0),
                                child: ServiceCard(product: products[index]),
                              );
                            },
                          ),
              ),
              SizedBox(height: 20.0),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  thickness: 1,
                  color: Color(0xFF005187),
                ),
              ),
              SizedBox(height: 10.0),*/
                  Container(
                      padding: EdgeInsets.only(
                          top: 0, bottom: 8, right: 16, left: 16),
                      decoration: BoxDecoration(),
                      child: Column(
                          crossAxisAlignment: selectedLanguage == "Arabic"
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: EdgeInsets.only(left: 10.0),
                              child: Text(
                                translate('Parcourir les prestataires',
                                    AllArabic, AllEnglish),
                                style: TextStyle(
                                  color: Color(0xFF005187),
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                  fontFamily:
                                      'YourCustomFont', // Replace with your custom font
                                ),
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Container(
                              margin: EdgeInsets.only(left: 10.0),
                              child: Text(
                                translate(
                                    'Trouvez le prestataire qui vous convient',
                                    AllArabic,
                                    AllEnglish),
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14.0,
                                  fontFamily:
                                      'YourCustomFont', // Replace with your custom font
                                ),
                              ),
                            ),
                          ])),
                  Container(
                    height: (bool_prestatire || demoPrestataires.length == 0)
                        ? 100
                        : 180,
                    padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                    child: bool_prestatire
                        ? Center(child: CircularProgressIndicator())
                        : demoPrestataires.length == 0
                            ? Center(
                                child: Text(
                                  translate('Aucune donnée disponible',
                                      AllArabic, AllEnglish),
                                ),
                              )
                            : ListView.builder(
                                reverse: selectedLanguage == "Arabic",
                                scrollDirection: Axis.horizontal,
                                itemCount: demoPrestataires.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.only(right: 8.0),
                                    child: prestatire_card_home(
                                        prestataire: demoPrestataires[index]),
                                  );
                                },
                              ),
                  ),
                  SizedBox(height: 20.0),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(
                      thickness: 1,
                      color: Color(0xFF005187),
                    ),
                  ),
                  SizedBox(height: 10.0),
                  /*  Container(
                  padding:
                      EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 16),
                  decoration: BoxDecoration(),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Les prestations Sport',
                            style: TextStyle(
                              color: Color(0xFF005187),
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                        SizedBox(height: 8.0),
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Voici les prestations les plus demandées',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14.0,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                      ])),
              Container(
                height: 235.0,
                padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    List<Product> prod = products;
                    for (int i = 0; i < prod.length; i++) {
                      prod[i].imageUrl =
                          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRXjU0ve7d7ePt6bPv9dQr7aJ-1s5ssmfHUQg&usqp=CAU";
                    }
                    return Padding(
                      padding: EdgeInsets.only(right: 8.0),
                      child: ServiceCard(product: prod[index]),
                    );
                  },
                ),
              ),
              SizedBox(height: 20.0),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  thickness: 1,
                  color: Color(0xFF005187),
                ),
              ),
              SizedBox(height: 10.0),
              Container(
                  padding:
                      EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 16),
                  decoration: BoxDecoration(),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Les prestations Famille',
                            style: TextStyle(
                              color: Color(0xFF005187),
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                        SizedBox(height: 8.0),
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Trouvez le service qui vous convient',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14.0,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                      ])),
              Container(
                height: 235.0,
                padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    List<Product> prod = products;
                    for (int i = 0; i < prod.length; i++) {
                      prod[i].imageUrl =
                          "https://img.freepik.com/free-vector/flat-design-family-symbol_23-2149282971.jpg";
                    }
                    return Padding(
                      padding: EdgeInsets.only(right: 8.0),
                      child: ServiceCard(product: prod[index]),
                    );
                  },
                ),
              ),
              SizedBox(height: 20.0),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  thickness: 1,
                  color: Color(0xFF005187),
                ),
              ),
              SizedBox(height: 10.0),
              Container(
                  padding:
                      EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 16),
                  decoration: BoxDecoration(),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Les prestations Cuisine',
                            style: TextStyle(
                              color: Color(0xFF005187),
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                        SizedBox(height: 8.0),
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Trouvez le service qui vous convient',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14.0,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                      ])),
              Container(
                height: 235.0,
                padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    List<Product> prod = products;
                    for (int i = 0; i < prod.length; i++) {
                      prod[i].imageUrl =
                          "https://www.shutterstock.com/image-photo/mexican-food-many-dishes-cuisine-260nw-2067116069.jpg";
                    }
                    return Padding(
                      padding: EdgeInsets.only(right: 8.0),
                      child: ServiceCard(product: prod[index]),
                    );
                  },
                ),
              ),
              SizedBox(height: 20.0),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  thickness: 1,
                  color: Color(0xFF005187),
                ),
              ),
              SizedBox(height: 10.0),
              Container(
                  padding:
                      EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 16),
                  decoration: BoxDecoration(),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Les prestations Voyages',
                            style: TextStyle(
                              color: Color(0xFF005187),
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                        SizedBox(height: 8.0),
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Trouvez le service qui vous convient',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14.0,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                      ])),
              Container(
                height: 235.0,
                padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    List<Product> prod = products;
                    for (int i = 0; i < prod.length; i++) {
                      prod[i].imageUrl =
                          "https://wwwnc.cdc.gov/travel/images/travel-industry-air.jpg";
                    }
                    return Padding(
                      padding: EdgeInsets.only(right: 8.0),
                      child: ServiceCard(product: prod[index]),
                    );
                  },
                ),
              ),
              SizedBox(height: 20.0),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  thickness: 1,
                  color: Color(0xFF005187),
                ),
              ),
              SizedBox(height: 10.0),
              Container(
                  padding:
                      EdgeInsets.only(top: 0, bottom: 8, right: 16, left: 16),
                  decoration: BoxDecoration(),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Les prestations Technologie',
                            style: TextStyle(
                              color: Color(0xFF005187),
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                        SizedBox(height: 8.0),
                        Container(
                          margin: EdgeInsets.only(left: 10.0),
                          child: Text(
                            'Trouvez le service qui vous convient',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14.0,
                              fontFamily:
                                  'YourCustomFont', // Replace with your custom font
                            ),
                          ),
                        ),
                      ])),
              Container(
                height: 235.0,
                padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    List<Product> prod = products;
                    for (int i = 0; i < prod.length; i++) {
                      prod[i].imageUrl =
                          "https://img.freepik.com/free-photo/futuristic-smart-city-with-5g-global-network-technology_53876-98438.jpg";
                    }
                    return Padding(
                      padding: EdgeInsets.only(right: 8.0),
                      child: ServiceCard(product: prod[index]),
                    );
                  },
                ),
              ),
              SizedBox(height: 20.0),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  thickness: 1,
                  color: Color(0xFF005187),
                ),
              ),
              SizedBox(height: 10.0),*/
                  Container(
                      padding: EdgeInsets.only(
                          top: 0, bottom: 8, right: 16, left: 16),
                      decoration: BoxDecoration(),
                      child: Column(
                          crossAxisAlignment: selectedLanguage == "Arabic"
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: EdgeInsets.only(left: 10.0),
                              child: Text(
                                translate('Comment ça marche ?', AllArabic,
                                    AllEnglish),
                                style: TextStyle(
                                  color: Color(0xFF005187),
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                  fontFamily:
                                      'YourCustomFont', // Replace with your custom font
                                ),
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Container(
                              margin: EdgeInsets.only(left: 10.0),
                              child: Text(
                                translate(
                                    'Service en un clic est la solution pour vous.',
                                    AllArabic,
                                    AllEnglish),
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14.0,
                                  fontFamily:
                                      'YourCustomFont', // Replace with your custom font
                                ),
                              ),
                            ),
                          ])),
                  Container(
                      padding: EdgeInsets.only(right: 16, left: 16.0),
                      child: Padding(
                        padding: EdgeInsets.only(
                            right:
                                16.0), // Adjust the horizontal padding as needed
                        child: SingleChildScrollView(
                          reverse: selectedLanguage == "Arabic",
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              SectionItem(
                                  translate('Publier une offre', AllArabic,
                                      AllEnglish),
                                  translate(
                                      'C’est gratuit et facile de publier une offre d’emploi.',
                                      AllArabic,
                                      AllEnglish),
                                  'assets/download-removebg-preview (41).png',
                                  selectedLanguage),
                              SectionItem(
                                  translate('Choisir une bricoleur', AllArabic,
                                      AllEnglish),
                                  translate(
                                      'Choisissez le bricoleur qui vous convient.',
                                      AllArabic,
                                      AllEnglish),
                                  'assets/download-removebg-preview (42).png',
                                  selectedLanguage),
                              SectionItem(
                                  translate('Payez en toute sécurité',
                                      AllArabic, AllEnglish),
                                  translate(
                                      'Payez en toute sécurité sur notre plateforme.',
                                      AllArabic,
                                      AllEnglish),
                                  'assets/download-removebg-preview (43).png',
                                  selectedLanguage),
                              SectionItem(
                                  translate(
                                      'Support 24/7', AllArabic, AllEnglish),
                                  translate(
                                      'Notre équipe est disponible 24/7 pour vous aider',
                                      AllArabic,
                                      AllEnglish),
                                  'assets/download-removebg-preview (44).png',
                                  selectedLanguage),
                            ],
                          ),
                        ),
                      )),
                  SizedBox(height: 20.0),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(
                      thickness: 1,
                      color: Color(0xFF005187),
                    ),
                  ),
                  SizedBox(height: 10.0),
                  Container(
                      padding: EdgeInsets.only(
                          top: 0, bottom: 8, right: 16, left: 16),
                      decoration: BoxDecoration(),
                      child: Column(
                          crossAxisAlignment: selectedLanguage == "Arabic"
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: EdgeInsets.only(left: 10.0),
                              child: Text(
                                translate('Les prestations par ville',
                                    AllArabic, AllEnglish),
                                style: TextStyle(
                                  color: Color(0xFF005187),
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                  fontFamily:
                                      'YourCustomFont', // Replace with your custom font
                                ),
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Container(
                              margin: EdgeInsets.only(left: 10.0),
                              child: Text(
                                translate(
                                    'Trouvez le service qui vous convient',
                                    AllArabic,
                                    AllEnglish),
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14.0,
                                  fontFamily:
                                      'YourCustomFont', // Replace with your custom font
                                ),
                              ),
                            ),
                          ])),
                  Container(
                    height:
                        (ciiities || moroccanCities.length == 0) ? 75 : 150.0,
                    padding: EdgeInsets.fromLTRB(16.0, 5.0, 5.0, 5.0),
                    child: ciiities
                        ? Center(child: CircularProgressIndicator())
                        : moroccanCities.length == 0
                            ? Center(
                                child: Text(
                                  translate('Aucune donnée disponible',
                                      AllArabic, AllEnglish),
                                ),
                              )
                            : ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: moroccanCities.length,
                                reverse: selectedLanguage == "Arabic",
                                itemBuilder: (context, index) {
                                  return Padding(
                                      padding: EdgeInsets.only(right: 8.0),
                                      child: Container(
                                        width: 200,
                                        child: CityCart(
                                            city: moroccanCities[index]),
                                      ));
                                },
                              ),
                  ),
                  SizedBox(height: 40),
                ])))));
  }

  int _calculateCrossAxisCount(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = (screenWidth / 150).floor();
    return crossAxisCount;
  }
}
