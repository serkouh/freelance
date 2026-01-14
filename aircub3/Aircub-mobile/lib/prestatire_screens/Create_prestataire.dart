import 'dart:convert';
import 'package:aircub/prestatire_screens/list_prestation.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/Client/categories.dart';
import 'package:http/http.dart' as http;
import '../models/Client/city.dart';
import '../transition/drawer_tr.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

class Create_prestataire extends StatefulWidget {
  @override
  _Create_prestataireState createState() => _Create_prestataireState();
}

class _Create_prestataireState extends State<Create_prestataire> {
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

  int currentStep = 0;
  List<TextEditingController> _textFieldController = [TextEditingController()];
  TextEditingController commision = TextEditingController();
  TextEditingController PrixVsisible = TextEditingController();
  TextEditingController total = TextEditingController();
  List<Category2> allCategories = [];
  Category2? categorieselected;

  String titre = '';
  String Comission = "";
  String? disponibilite;
  String categorie = '';
  String subcategory = '';
  String prixFix = '';
  String Prixvisible = '';
  String totalpres = '';
  String description = '';
  String? service;
  String? Tax;
  String inclus = '';
  String avantage = '';
  String? selectedsub;
  String? selectedsubid;
  List<String> subcat = [];
  List<int> subcatids = [];
  bool tarificationPersonnalisee = false;
  bool prixFixe = true;
  double prix = 0.00;
  double commissionAircube = 0.0;
  double tax = 0.0;
  bool prixVisibleSurLeSiteWeb = true;
  bool paiementALaLivraison = true;
  double totalPrestataire = 0.0;
  int nbr_widgets = 0;
  List<XFile> selectedFiles = [];
  final _formKey = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  List<City> moroccanCities = [];
  List<City?> selectedCities = [];
  bool hieght1 = false;
  bool hieght2 = false;
  bool hieght3 = false;
  bool hieght4 = false;
  bool hieght5 = false;
  bool hieght6 = false;
  Future<void> getCities() async {
    try {
      final response = await http.get(
        Uri.parse('https://app.aircub.ma/api/cities'),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> cityData = json.decode(response.body);

        List<City> cities = cityData.map((data) {
          return City(
            id: data['id'],
            name: data['label_fr'].toString(),
            nameAR: data['label_ar'].toString(),
            nameEN: data['label_en'].toString(),
            imageUrl:
                "https://a.travel-assets.com/findyours-php/viewfinder/images/res70/469000/469964-Hassan-Ii-Mosque.jpg",
          );
        }).toList();
        setState(() {
          moroccanCities = cities;
        });
      } else {
        print('Error 1 : ${response.statusCode}');
      }
    } catch (error) {
      print('Error 2 : $error');
    }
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

            List<Category2> cat = categoriesData.map((category) {
              List<int> subcatid = [];
              List<String> subcatlabel = [];
              List<String> subcatlabelEN = [];
              List<String> subcatlabelAR = [];
              List<String> subcatimg = [];
              List<bool> subcatselected = [];

              if (category['sub_categories'] != null) {
                // If there are subcategories, map them
                List<dynamic> subCategoriesData = category['sub_categories'];
                subCategoriesData.forEach((subCategory2) {
                  subcatid.add(subCategory2['id']);
                  subcatlabel.add(subCategory2['label_fr'].toString());
                  subcatlabelEN.add(subCategory2['label_en'].toString());
                  subcatlabelAR.add(subCategory2['label_ar'].toString());
                  subcatimg.add(
                      "https://www.visitmorocco.com/sites/default/files/styles/thumbnail_destination_background_top5/public/thumbnails/image/la-mosquee-hassan-ii-au-coucher-du-soleil-a-casablanca-maroc.jpg");
                  subcatselected.add(false);
                });
              }

              return Category2(
                  porcentage: category['percentage'].toString(),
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
            print('Error 4 : Invalid response structure');
          }
        } else {
          print('Error 3 : ${response.statusCode}');
        }
      } while (currentPage <= maxpages); // Loop until all pages are fetched
    } catch (error) {
      print('Error 5 : $error');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getCategories();
    getCities();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(
            translate('Creation prestation', AllArabic, AllEnglish),
          ),
          backgroundColor: Color(0xFF005187),
        ),
        body: Theme(
          data: ThemeData(
              primarySwatch: MaterialColor(0xFF005187, {
                50: Color(0xFFE6F0F7),
                100: Color(0xFFB3D3EB),
                200: Color(0xFF80B5DF),
                300: Color(0xFF4D97D3),
                400: Color(0xFF267FCA),
                500: Color(0xFF005187),
                600: Color(0xFF004A7A),
                700: Color(0xFF00436B),
                800: Color(0xFF003D5C),
                900: Color(0xFF002E3F),
              }),
              colorScheme: ColorScheme.light(primary: Color(0xFF005187))),
          child: Stepper(
            type: StepperType.horizontal,
            currentStep: currentStep,
            //   onStepTapped: (step) => goTo(step),
            onStepCancel: cancel,
            onStepContinue: next,
            controlsBuilder: (BuildContext context, ControlsDetails details) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: <Widget>[
                  Container(
                    margin: EdgeInsets.only(top: 8.0),
                    child: ElevatedButton(
                      onPressed: next,
                      style: ElevatedButton.styleFrom(
                        primary: Color(0xFF005187),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        elevation: 3.0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(currentStep != 2
                              ? Icons.navigate_next
                              : Icons.send), // Add the icon here
                          SizedBox(
                              width:
                                  8.0), // Add some spacing between the icon and text
                          Text(currentStep != 2
                              ? translate('Suivant', AllArabic, AllEnglish)
                              : translate('Envoyer', AllArabic, AllEnglish)),
                        ],
                      ),
                    ),
                  ),
                  if (currentStep != 0)
                    Container(
                      margin: EdgeInsets.only(top: 8.0),
                      child: ElevatedButton(
                        onPressed: details.onStepCancel,
                        style: TextButton.styleFrom(
                          primary: Color(0xFF005187),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.navigate_before), // Add the icon here
                            SizedBox(width: 8.0),
                            Text(translate('Retour', AllArabic, AllEnglish)),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
            steps: [
              Step(
                title: Text(translate('Step 1', AllArabic, AllEnglish)),
                content: Container(
                    // padding: const EdgeInsets.all(16.0),
                    child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                                height: hieght1 ? 80 : 50,
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    labelText: translate(
                                        'Titre*', AllArabic, AllEnglish),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(12),
                                          bottomLeft: Radius.circular(12),
                                          topLeft: Radius.circular(12),
                                          bottomRight: Radius.circular(12)),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    setState(() {
                                      titre = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      setState(() {
                                        hieght1 = true;
                                      });
                                      return 'Titre cannot be empty';
                                    }
                                    setState(() {
                                      hieght1 = false;
                                    });
                                    return null;
                                  },
                                )),
                            SizedBox(height: 10.0),
                            Container(
                              height: 60,
                              child: DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  labelText: translate(
                                      'Disponibilite', AllArabic, AllEnglish),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                value: disponibilite,
                                items: [
                                  "Oui",
                                  "Non"
                                ].map<DropdownMenuItem<String>>((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0),
                                      child: Text(value),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    disponibilite = value!;
                                  });
                                },
                              ),
                            ),
                            SizedBox(height: 10.0),
                            Container(
                              height: 60,
                              child: DropdownButtonFormField<Category2>(
                                decoration: InputDecoration(
                                  labelText: translate(
                                      'Categories', AllArabic, AllEnglish),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                value: categorieselected,
                                items: allCategories
                                    .map<DropdownMenuItem<Category2>>(
                                  (Category2 value) {
                                    return DropdownMenuItem<Category2>(
                                      value: value,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0),
                                        child: Text(value.label),
                                      ),
                                    );
                                  },
                                ).toList(),
                                onChanged: (Category2? value) {
                                  setState(() {
                                    selectedsub = null;
                                    selectedsubid = null;
                                    categorieselected = value!;
                                    subcat = value.subcatlabel;
                                    subcatids = value.subcatid;
                                    commision.text = value.porcentage;
                                  });
                                },
                              ),
                            ),
                            SizedBox(height: 10.0),
                            if (subcat.isNotEmpty)
                              Container(
                                height: 60,
                                child: DropdownButtonFormField<String>(
                                  decoration: InputDecoration(
                                    labelText: translate(
                                        'Subcategories', AllArabic, AllEnglish),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  value: selectedsub,
                                  items: subcat.map<DropdownMenuItem<String>>(
                                      (String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0),
                                        child: Text(value),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      selectedsub = value!;
                                      selectedsubid =
                                          subcatids[subcat.indexOf(value)]
                                              .toString();
                                    });
                                  },
                                ),
                              ),
                            if (subcat.isNotEmpty) SizedBox(height: 10.0),
                            Container(
                                height: hieght2 ? 80 : 50,
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    labelText: translate(
                                        'Description', AllArabic, AllEnglish),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(12),
                                          bottomLeft: Radius.circular(12),
                                          topLeft: Radius.circular(12),
                                          bottomRight: Radius.circular(12)),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    setState(() {
                                      description = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      setState(() {
                                        hieght2 = true;
                                      });
                                      return 'Description cannot be empty';
                                    }
                                    setState(() {
                                      hieght2 = false;
                                    });
                                    return null;
                                  },
                                )),
                            SizedBox(height: 10.0),
                            Container(
                              padding: EdgeInsets.all(8.0),
                              child: MultiSelectDialogField<City?>(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color: Colors.black, width: 1.0),
                                    top: BorderSide(
                                        color: Colors.black, width: 1.0),
                                    left: BorderSide(
                                        color: Colors.black, width: 1.0),
                                    right: BorderSide(
                                        color: Colors.black, width: 1.0),
                                  ),
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                                items: moroccanCities
                                    .map((e) => MultiSelectItem(e, e.name))
                                    .toList(),
                                listType: MultiSelectListType.CHIP,
                                onConfirm: (List<City?> values) {
                                  selectedCities = values;
                                },
                                // Customize the dropdown button appearance
                                title: Text(
                                  translate('Sélectionner des villes',
                                      AllArabic, AllEnglish),
                                  style: TextStyle(color: Color(0xFF005187)),
                                ),
                                buttonIcon: Icon(
                                  Icons.arrow_drop_down,
                                  color: Color(0xFF005187),
                                ),
                                buttonText: Text(
                                  selectedCities.isNotEmpty
                                      ? 'Nombre de vill choisi : ${selectedCities.length}'
                                      : 'Choisir une ville ',
                                  style: TextStyle(
                                    color: Color(0xFF005187),
                                  ),
                                ),
                                selectedColor: Color(0xFF005187),
                                checkColor: Color(0xFF005187),
                                selectedItemsTextStyle:
                                    TextStyle(color: Colors.white),
                              ),
                            ),

                            /*  InkWell(
                              onTap: () {
                                _showCitySelectionDialog(context);
                              },
                              child: Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Selected Cities:',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                    Text(
                                      selectedCities.isNotEmpty
                                          ? selectedCities
                                              .map((city) => city.name)
                                              .join(', ')
                                          : 'Select Cities',
                                      style: TextStyle(
                                          fontSize: 16, color: Color(0xFF005187)),
                                    ),
                                  ],
                                ),
                              ),
                            ),*/
                            SizedBox(height: 10.0),
                            Container(
                                height: hieght3 ? 80 : 50,
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    labelText: translate(
                                        'Avantage', AllArabic, AllEnglish),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.only(
                                          topRight: Radius.circular(12),
                                          bottomLeft: Radius.circular(12),
                                          topLeft: Radius.circular(12),
                                          bottomRight: Radius.circular(12)),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    setState(() {
                                      avantage = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      setState(() {
                                        hieght3 = true;
                                      });
                                      return 'Avantage cannot be empty';
                                    }
                                    setState(() {
                                      hieght3 = false;
                                    });
                                    return null;
                                  },
                                )),
                            SizedBox(height: 10.0),
                            Container(
                                height: 50,
                                margin: EdgeInsets.only(bottom: 10.0),
                                child: Row(
                                  children: [
                                    Container(
                                        height: 50,
                                        width:
                                            MediaQuery.of(context).size.width -
                                                100,
                                        child: TextFormField(
                                          controller: _textFieldController[0],
                                          decoration: InputDecoration(
                                            labelText: translate('Matériel',
                                                AllArabic, AllEnglish),
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.only(
                                                // topRight: Radius.circular(12),
                                                bottomLeft: Radius.circular(12),
                                                topLeft: Radius.circular(12),
                                                // bottomRight: Radius.circular(12)
                                              ),
                                            ),
                                          ),
                                          onChanged: (value) {
                                            setState(() {
                                              inclus = value;
                                            });
                                          },
                                        )),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          nbr_widgets++;
                                          _textFieldController
                                              .add(TextEditingController());
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                            color: Color(0xFF005187),
                                            borderRadius: BorderRadius.only(
                                                topRight: Radius.circular(12),
                                                // bottomLeft: Radius.circular(12),
                                                // topLeft: Radius.circular(12),
                                                bottomRight:
                                                    Radius.circular(12))),
                                        padding: EdgeInsets.all(16.0),
                                        child: Icon(
                                          Icons.add,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  ],
                                )),
                            for (int i = 0; i < nbr_widgets; i++)
                              Container(
                                  margin: EdgeInsets.only(bottom: 10.0),
                                  height: 50,
                                  child: Row(
                                    children: [
                                      Container(
                                          height: 50,
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width -
                                              100,
                                          child: TextFormField(
                                            controller:
                                                _textFieldController[i + 1],
                                            decoration: InputDecoration(
                                              labelText: translate('Matériel',
                                                  AllArabic, AllEnglish),
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.only(
                                                  // topRight: Radius.circular(12),
                                                  bottomLeft:
                                                      Radius.circular(12),
                                                  topLeft: Radius.circular(12),
                                                  // bottomRight: Radius.circular(12)
                                                ),
                                              ),
                                            ),
                                            onChanged: (value) {
                                              setState(() {
                                                inclus = value;
                                              });
                                            },
                                          )),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            nbr_widgets--;
                                            _textFieldController
                                                .removeAt(i + 1);
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius: BorderRadius.only(
                                                  topRight: Radius.circular(12),
                                                  // bottomLeft: Radius.circular(12),
                                                  // topLeft: Radius.circular(12),
                                                  bottomRight:
                                                      Radius.circular(12))),
                                          padding: EdgeInsets.all(16.0),
                                          child: Icon(
                                            Icons.delete,
                                            color: Colors.white,
                                          ),
                                        ),
                                      )
                                    ],
                                  )),
                          ],
                        ))),
                isActive: currentStep == 0,
              ),
              Step(
                title: Text(
                  translate('Step 2', AllArabic, AllEnglish),
                ),
                content: Form(
                    key: _formKey2,
                    child: Column(
                      children: [
                        Container(
                          height: 60,
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText:
                                  translate('Service*', AllArabic, AllEnglish),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            value: service,
                            items: [
                              'Heures',
                              'Jours',
                              'Services',
                            ].map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Text(value),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                service = value!;
                              });
                            },
                          ),
                        ),
                        SizedBox(height: 10.0),
                        Container(
                            height: hieght4 ? 80 : 50,
                            child: TextFormField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: translate(
                                    'Prix fix*', AllArabic, AllEnglish),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomLeft: Radius.circular(12),
                                      topLeft: Radius.circular(12),
                                      bottomRight: Radius.circular(12)),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  prixFix = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  setState(() {
                                    hieght4 = true;
                                  });
                                  return 'Titre cannot be empty';
                                }
                                setState(() {
                                  hieght4 = false;
                                });
                                return null;
                              },
                            )),
                        SizedBox(height: 10.0),
                        Container(
                            height: 50,
                            child: TextFormField(
                              controller: commision,
                              keyboardType: TextInputType.number,
                              readOnly: true,
                              decoration: InputDecoration(
                                labelText: translate('Comission Aircube(%)',
                                    AllArabic, AllEnglish),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomLeft: Radius.circular(12),
                                      topLeft: Radius.circular(12),
                                      bottomRight: Radius.circular(12)),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  Comission = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Disponibilité cannot be empty';
                                }
                                return null;
                              },
                            )),
                        SizedBox(height: 10.0),
                        Container(
                          height: 60,
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText:
                                  translate('Tax*', AllArabic, AllEnglish),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            value: Tax,
                            items: [
                              'No tax',
                              '5 %',
                              '10 %',
                              '15 %',
                              '20 %',
                            ].map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Text(value),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              double taxman = 0;
                              if (value == '5 %') {
                                taxman = 5;
                              }
                              if (value == '10 %') {
                                taxman = 10;
                              }
                              if (value == '15 %') {
                                taxman = 15;
                              }
                              if (value == '20 %') {
                                taxman = 20;
                              }
                              setState(() {
                                Tax = value!;
                                PrixVsisible.text =
                                    ((((double.parse(commision.text) / 100) *
                                                    double.parse(prixFix)) +
                                                ((double.parse(commision.text) /
                                                            100) *
                                                        double.parse(prixFix)) *
                                                    taxman /
                                                    100) +
                                            double.parse(prixFix))
                                        .toStringAsFixed(2);
                                total
                                    .text = ((double.parse(PrixVsisible.text)) -
                                        (double.parse(commision.text) / 100) *
                                            double.parse(PrixVsisible.text))
                                    .toStringAsFixed(2);
                              });
                            },
                          ),
                        ),
                        SizedBox(height: 10.0),
                        Container(
                            height: hieght5 ? 80 : 50,
                            child: TextFormField(
                              controller: PrixVsisible,
                              readOnly: true,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: translate(
                                    'Le prix visible sur le site web*',
                                    AllArabic,
                                    AllEnglish),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomLeft: Radius.circular(12),
                                      topLeft: Radius.circular(12),
                                      bottomRight: Radius.circular(12)),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  Prixvisible = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  setState(() {
                                    hieght5 = true;
                                  });
                                  return 'prix cannot be empty';
                                }
                                setState(() {
                                  hieght5 = false;
                                });
                                return null;
                              },
                            )),
                        SizedBox(height: 10.0),
                        Container(
                            height: hieght6 ? 80 : 50,
                            child: TextFormField(
                              controller: total,
                              readOnly: true,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: translate(
                                    'Total Prestataire', AllArabic, AllEnglish),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomLeft: Radius.circular(12),
                                      topLeft: Radius.circular(12),
                                      bottomRight: Radius.circular(12)),
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  totalpres = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  setState(() {
                                    hieght6 = true;
                                  });
                                  return 'Total cannot be empty';
                                }
                                setState(() {
                                  hieght6 = false;
                                });
                                return null;
                              },
                            )),
                        SizedBox(height: 10.0),
                        CheckboxListTile(
                          title: Text(
                            translate(
                                'Paiement en espèce', AllArabic, AllEnglish),
                          ),
                          value: prixFixe,
                          onChanged: (value) {
                            setState(() {
                              prixFixe = value!;
                            });
                          },
                        ),
                      ],
                    )),
                isActive: currentStep == 1,
              ),
              Step(
                title: Text(
                  translate('Step 3', AllArabic, AllEnglish),
                ),
                content: Column(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        ImagePicker imagePicker = ImagePicker();
                        List<XFile>? pickedFiles =
                            await imagePicker.pickMultiImage();

                        if (pickedFiles != null && pickedFiles.isNotEmpty) {
                          setState(() {
                            selectedFiles.addAll(pickedFiles);
                          });
                        }
                      },
                      child: Container(
                        height: 100,
                        width: MediaQuery.of(context).size.width * 0.8,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, size: 40),
                            Text(
                              translate('Click to choose images', AllArabic,
                                  AllEnglish),
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (selectedFiles != null && selectedFiles.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (int index = 0;
                                index < selectedFiles.length;
                                index++)
                              ListTile(
                                title: Text(
                                  '${selectedFiles[index].name}',
                                  style: TextStyle(fontSize: 16),
                                ),
                                trailing: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      selectedFiles.removeAt(index);
                                    });
                                  },
                                  child: Text(
                                    translate('Delete', AllArabic, AllEnglish),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                isActive: currentStep == 2,
                state: StepState.indexed,
              ),
            ],
          ),
        ));
  }

  void goTo(int step) {
    setState(() {
      currentStep = step;
    });
  }

  void next() {
    print(_textFieldController.length);
    for (int i = 0; i < _textFieldController.length; i++) {
      print(_textFieldController[i].text);
    }
    if (currentStep == 0) {
      if (_formKey.currentState!.validate()) {
        if (selectedCities != [] && disponibilite != null) {
          goTo(currentStep + 1);
        } else {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            notificationPosition: NotificationPosition.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text("Choisir une vill ou une diponibilite"),
            onDismiss: () {},
          ).show(context);
        }
      }
    } else if (currentStep == 1) {
      if (_formKey2.currentState!.validate()) {
        if (validateFields()) {
          goTo(currentStep + 1);
        } else {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            notificationPosition: NotificationPosition.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text("Choisir un servie ou un tax"),
            onDismiss: () {},
          ).show(context);
        }
      }
    } else {
      createPrestatire();
    }
  }

  void cancel() {
    if (currentStep > 0) {
      goTo(currentStep - 1);
    }
  }

  bool validateFields() {
    bool isValid = true;

    // Validation logic for each TextFormField
    if (Tax == null || service == '') {
      isValid = false;
    }

    if (service == null) {
      isValid = false;
    }

    // Additional validation logic for other form elements can be added here

    return isValid;
  }

  Future<void> createPrestatire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/prestation';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? Nom = prefs.getString('firstname').toString();
    String? Prenom = prefs.getString('lastname').toString();
    List<String> list = [];
    for (TextEditingController T in _textFieldController) {
      list.add(T.text);
    }
    Map<String, dynamic> requestBody = {
      "availability": disponibilite,
      "title": titre,
      "category": categorieselected!.id.toString(),
      "tarification": service,
      "description": description,
      "avantage": avantage,
      "inclus": list,
      "price": PrixVsisible.text,
      "pricefixe": prixFix,
      "brut": total.text,
      "comission": (double.parse(Prixvisible) * 0.15),
      "Sous-catégories": [selectedsubid],
      "images": [],
      "images.*": "",
      "villes": selectedCities.map((city) => city?.id ?? -1).toList(),
      "tax": Tax,
    };
    requestBody.forEach((key, value) {
      print('$key: $value');
    });
    final http.Response response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Reservation successful');
      ElegantNotification.success(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Success'),
        description: const Text('ajout sucess'),
        onDismiss: () {},
      ).show(context);
      Future.delayed(Duration(seconds: 1), () {
        // Navigate to another page after 1 second
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ListPrestationPage()),
        );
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
}
