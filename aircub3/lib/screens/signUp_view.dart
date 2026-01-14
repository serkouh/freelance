import 'dart:convert';
import 'dart:io';

import 'package:aircub3/screens/home_page.dart';
import 'package:aircub3/screens/login_view.dart';
import 'package:aircub3/transition/signup_tr.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:file_picker/file_picker.dart';

import 'package:http/http.dart' as http;
import 'package:toggle_switch/toggle_switch.dart';

import '../models/Client/categories.dart';
import '../models/Client/city.dart';
import '../transition/drawer_tr.dart';

class SignUpView extends StatefulWidget {
  bool comes;

  SignUpView({Key? key, required this.comes}) : super(key: key);

  @override
  _SignUpViewState createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  TextEditingController nameController = TextEditingController();
  TextEditingController prenameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController adresseController = TextEditingController();
  TextEditingController price = TextEditingController();
  TextEditingController ICEPRO = TextEditingController();
  bool obscureText = true;
  bool obscureText2 = true;

  bool client = true;
  late GoogleMapController mapController;
  LatLng currentPosition = LatLng(35.7595, -5.8330);
  bool protrue = true;
  bool profalse = false;
  bool instantane = false;
  bool acceptConditions = false;
  final _formKey = GlobalKey<FormState>();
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

  List<Category> allCategories = [];
  Category? Categorie;
  Category? Metier;

  @override
  void initState() {
    super.initState();
    getCities();
    getCategories();
    _loadLanguage();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> getCurrentLocation() async {
    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      currentPosition = LatLng(position.latitude, position.longitude);
    });
    mapController
        .animateCamera(CameraUpdate.newLatLngZoom(currentPosition, 13));
    getAddressFromCoordinates(position.latitude, position.longitude);
  }

  Future<void> getAddressFromCoordinates(
      double latitude, double longitude) async {
    try {
      final apiKey = 'AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc';
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$apiKey';
      final response = await http.get(Uri.parse(url));
      final decodedResponse = json.decode(response.body);

      if (decodedResponse['status'] == 'OK') {
        final results = decodedResponse['results'] as List<dynamic>;
        if (results.isNotEmpty) {
          final addressComponents =
              results.first['formatted_address'] as String;

          setState(() {
            adresseController.text = addressComponents;
          });

          print('Formatted Address: $addressComponents');
        } else {
          print('No results found');
        }
      } else {
        print('Error: ${decodedResponse['error_message']}');
      }
    } catch (e) {
      print('Error getting address: $e');
    }
  }

  void _onMapTap(LatLng location) {
    setState(() {
      currentPosition = location;
    });
    getAddressFromCoordinates(location.latitude, location.longitude);
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.white,
          resizeToAvoidBottomInset: false,
          body: SingleChildScrollView(
            child: Column(
              children: [
                if (size.width > 600)
                  _buildLargeScreen(size)
                else
                  _buildSmallScreen(size),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLargeScreen(Size size) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: RotatedBox(
            quarterTurns: 3,
            child: Container(
              height: size.height * 0.3,
              width: double.infinity,
              color:
                  const Color(0xFF005187), // Replace with your background color
              child: const Center(
                child: Text(
                  'Large Screen Content',
                  style: TextStyle(fontSize: 20),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: size.width * 0.06),
        Expanded(
          flex: 5,
          child: _buildMainBody(size),
        ),
      ],
    );
  }

  List<City> moroccanCities = [];
  City? selectedcity;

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

  File? CINfront;
  File? CINback;
  File? permi;
  File? cartegris;
  File? Profilepicture;

  Future<void> _getImage(int index, bool pdf) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.camera),
                title: Text(
                  translate('Prendre une photo', signup_arabic, signup_english),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final pickedFile =
                      await picker.pickImage(source: ImageSource.camera);
                  _handleImagePickResult(pickedFile!, index);
                },
              ),
              ListTile(
                leading: Icon(Icons.image),
                title: Text(
                  translate('Sélectionner depuis la galerie', signup_arabic,
                      signup_english),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final pickedFile =
                      await picker.pickImage(source: ImageSource.gallery);
                  _handleImagePickResult(pickedFile!, index);
                },
              ),
              if (pdf)
                ListTile(
                  leading: Icon(Icons.picture_as_pdf),
                  title: Text(
                    translate(
                        'Sélectionner un PDF', signup_arabic, signup_english),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    FilePickerResult? result =
                        await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['pdf'],
                    );
                    if (result != null && result.files.isNotEmpty) {
                      _handlePdfPickResult(result.files.first, index);
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _handleImagePickResult(XFile pickedFile, int index) {
    setState(() {
      if (pickedFile != null) {
        if (index == 0) {
          CINfront = File(pickedFile.path);
        } else if (index == 1) {
          CINback = File(pickedFile.path);
        } else if (index == 2) {
          Profilepicture = File(pickedFile.path);
        } else if (index == 3) {
          cartegris = File(pickedFile.path);
        } else if (index == 4) {
          permi = File(pickedFile.path);
        }
      }
    });
  }

  void _handlePdfPickResult(PlatformFile pickedFile, int index) {
    setState(() {
      if (index == 0) {
        CINfront = File(pickedFile.path!);
      } else if (index == 1) {
        CINback = File(pickedFile.path!);
      } else if (index == 2) {
        Profilepicture = File(pickedFile.path!);
      } else if (index == 3) {
        cartegris = File(pickedFile.path!);
      } else if (index == 4) {
        permi = File(pickedFile.path!);
      }
    });
  }

  List<Category> List_metier = [];
  bool loading = true;

  Future<void> fetchmetier(int met) async {
    final response = await http
        .get(Uri.parse('https://app.aircub.ma/api/metiers-by-category/${met}'));
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final List<dynamic> jsonResponse = jsonDecode(response.body)['Metiers'];
      List<int> subcatid = [];
      List<String> subcatlabel = [];
      List<String> subcatlabelEN = [];
      List<String> subcatlabelAR = [];
      List<String> subcatimg = [];
      List<bool> subcatselected = [];

      List_metier = jsonResponse.map((data) {
        String avatarUrl = data['media'].isNotEmpty
            ? (data['media'][0]['original_url'])
            : "https://static.thenounproject.com/png/741653-200.png";
        return Category(
            labelEN: data['label_en'].toString(),
            labelAR: data['label_ar'].toString(),
            id: data['id'],
            label: data['label_fr'].toString(),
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
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });

      throw Exception('Failed to load services');
    }
    setState(() {
      loading = false;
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

  Widget _buildSmallScreen(Size size) {
    return Center(
      child: _buildMainBody(size),
    );
  }

  Widget _buildMainBody(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 20,
        ),
        Container(
          height: size.height * 0.1,
          width: size.width,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(15.0),
              bottomRight: Radius.circular(15.0),
            ),
            boxShadow: [
              // Your shadow configuration here
            ],
          ),
          child: Center(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(15.0),
                bottomRight: Radius.circular(15.0),
              ),
              child: Image.asset(
                "assets/brand-logo-v7-PAjHY5XN-removebg-preview.png",
                width: MediaQuery.of(context).size.width * 0.5,
                fit: BoxFit.cover,
                color: Color(0xFF005187),
              ),
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: EdgeInsets.only(left: 20.0),
            child: Text(
              translate('S\'inscrire', signup_arabic, signup_english),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        Center(
          child: Padding(
            padding: EdgeInsets.only(left: 20.0),
            child: Text(
              translate('Créez un compte pour commencer', signup_arabic,
                  signup_english),
              style: TextStyle(fontSize: 12),
            ),
          ),
        ),
        SizedBox(
          height: size.height * 0.03,
        ),
        Center(
          child: ToggleSwitch(
            minWidth: 120,
            minHeight: 40,
            cornerRadius: 20,
            activeBgColor: [Color(0xFF005187)],
            inactiveBgColor: Color.fromARGB(255, 157, 204, 235),
            activeFgColor: Colors.white,
            inactiveFgColor: Colors.white,
            initialLabelIndex: client ? 0 : 1,
            labels: [
              translate('Client', AllArabic, AllEnglish),
              translate('Prestataire', AllArabic, AllEnglish),
            ],
            icons: [Icons.person, Icons.business],
            onToggle: (index) {
              setState(() {
                client = index == 0 ? true : false;
              });
            },
          ),
        ),
        SizedBox(
          height: size.height * 0.02,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.account_circle),
                    hintText:
                        translate('Prénom', signup_arabic, signup_english),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  controller: prenameController,
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length < 6) {
                      return 'Veuillez entrer votre nom complet';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                TextFormField(
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.person),
                    hintText: translate('Nom', signup_arabic, signup_english),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  controller: nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length < 6) {
                      return 'Veuillez entrer votre nom complet';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                TextFormField(
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.phone),
                    hintText:
                        translate('Téléphone', signup_arabic, signup_english),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  keyboardType: TextInputType.phone,
                  controller: phoneController,
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length < 8) {
                      return 'Veuillez entrer votre numéro de téléphone';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                TextFormField(
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.email),
                    hintText: translate('Email', signup_arabic, signup_english),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  controller: emailController,
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length < 6) {
                      return 'Veuillez entrer votre adresse e-mail';
                    } else if (!value.contains('@')) {
                      return 'Veuillez entrer une adresse e-mail valide';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                TextFormField(
                  style: const TextStyle(fontSize: 16),
                  controller: passwordController,
                  obscureText: !obscureText,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(obscureText
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () {
                        setState(() {
                          obscureText = !obscureText;
                        });
                      },
                    ),
                    hintText: translate(
                        'Mot de passe', signup_arabic, signup_english),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length < 2) {
                      return 'Veuillez entrer un mot de passe';
                    } else if (value.length < 7) {
                      return 'Veuillez entrer au moins 8 caractères';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                TextFormField(
                  style: const TextStyle(fontSize: 16),
                  controller: confirmPasswordController,
                  obscureText: !obscureText2,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(obscureText2
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () {
                        setState(() {
                          obscureText2 = !obscureText2;
                        });
                      },
                    ),
                    hintText: translate('Confirmer le mot de passe',
                        signup_arabic, signup_english),
                    contentPadding: EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length < 2) {
                      return 'Veuillez confirmer votre mot de passe';
                    } else if (value != passwordController.text) {
                      return 'Les mots de passe ne correspondent pas';
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                if (!client)
                  Column(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 25, vertical: 10),
                      margin: const EdgeInsets.symmetric(horizontal: 25),
                      /*  decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.black),
          ),*/
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /*    SizedBox(
                            height: size.height * 0.02,
                          ),*/
                          Center(
                            child: Text(
                              translate('Êtes-vous une entreprise ?', AllArabic,
                                  AllEnglish),
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          //  SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Checkbox(
                                activeColor: Color(0xFF005187),
                                value: protrue,
                                onChanged: (value) {
                                  setState(() {
                                    protrue = value!;
                                    profalse = !value;
                                  });
                                },
                              ),
                              Text(
                                translate('Oui', AllArabic, AllEnglish),
                                style: TextStyle(fontSize: 16),
                              ),
                              SizedBox(
                                  width:
                                      20), // Adding space between checkbox and text
                              Checkbox(
                                activeColor: Color(0xFF005187),
                                value: profalse,
                                onChanged: (value) {
                                  setState(() {
                                    profalse = value!;
                                    protrue = !value;
                                  });
                                },
                              ),
                              Text(
                                translate('Non', AllArabic, AllEnglish),
                                style: TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                          // SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: TextField(
                              controller: ICEPRO,
                              enabled: protrue,
                              decoration: InputDecoration(
                                hintText: translate(
                                    'Entrer ICE', AllArabic, AllEnglish),
                                contentPadding: EdgeInsets.all(16),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(15)),
                                ),
                                fillColor:
                                    protrue ? Colors.white : Colors.grey[200],
                                filled: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextFormField(
                      style: const TextStyle(fontSize: 16),
                      controller: price,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.lock),
                        hintText:
                            translate('Prix / heure', AllArabic, AllEnglish),
                        contentPadding: EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            value.length < 8) {
                          return 'Veuillez confirmer votre mot de passe';
                        } else if (value != passwordController.text) {
                          return 'Les mots de passe ne correspondent pas';
                        }
                        return null;
                      },
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    Container(
                      height: 60,
                      child: DropdownButtonFormField<City>(
                        decoration: InputDecoration(
                          labelText:
                              translate('Les villes', AllArabic, AllEnglish),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        value: selectedcity,
                        items: moroccanCities
                            .map<DropdownMenuItem<City>>((City value) {
                          return DropdownMenuItem<City>(
                            value: value,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(selectedLanguage == "English"
                                  ? value.nameEN
                                  : selectedLanguage == "Arabic"
                                      ? value.nameAR
                                      : value.name),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedcity = value!;
                          });
                        },
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    Container(
                      height: 60,
                      child: DropdownButtonFormField<Category>(
                        decoration: InputDecoration(
                          labelText:
                              translate('Spécialité', AllArabic, AllEnglish),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        value: Categorie,
                        items: allCategories.map<DropdownMenuItem<Category>>(
                          (Category value) {
                            return DropdownMenuItem<Category>(
                              value: value,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Text(selectedLanguage == "English"
                                    ? value.labelEN
                                    : selectedLanguage == "Arabic"
                                        ? value.labelAR
                                        : value.label),
                              ),
                            );
                          },
                        ).toList(),
                        onChanged: (Category? value) {
                          List_metier = [];
                          fetchmetier(value!.id);

                          setState(() {
                            Categorie = value;
                          });
                        },
                      ),
                    ),
                    if (List_metier.isNotEmpty)
                      SizedBox(
                        height: size.height * 0.02,
                      ),
                    if (List_metier.isNotEmpty)
                      Container(
                        height: 60,
                        child: DropdownButtonFormField<Category>(
                          decoration: InputDecoration(
                            labelText:
                                translate('Metier', AllArabic, AllEnglish),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          value: Metier,
                          items: List_metier.map<DropdownMenuItem<Category>>(
                            (Category value) {
                              return DropdownMenuItem<Category>(
                                value: value,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Text(value.label),
                                ),
                              );
                            },
                          ).toList(),
                          onChanged: (Category? value) {
                            setState(() {
                              Metier = value;
                            });
                          },
                        ),
                      ),
                    SizedBox(
                      height: 8,
                    ),
                    TextFormField(
                      controller: adresseController,
                      maxLines: 3,
                      minLines: 1,

                      decoration: InputDecoration(
                        hintText: translate("Adresse", AllArabic, AllEnglish),
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      // Handle onChanged and save the updated value as needed
                    ),
                    SizedBox(
                      height: 8,
                    ),
                    Container(
                        height: 150,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                              15), // Adjust the radius as needed
                          boxShadow: [
                            BoxShadow(color: Colors.black26, blurRadius: 5.0)
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                              15), // Same radius as decoration
                          child: GoogleMap(
                            onMapCreated: (controller) {
                              mapController = controller;
                            },
                            onTap: _onMapTap,
                            initialCameraPosition: CameraPosition(
                              target: currentPosition,
                              zoom: 13,
                            ),
                            myLocationEnabled: true,
                            myLocationButtonEnabled: true,
                            markers: {
                              Marker(
                                markerId: MarkerId('current_position'),
                                position: currentPosition,
                                onDragEnd: (newPosition) {
                                  setState(() {
                                    currentPosition = newPosition;
                                  });
                                },
                                infoWindow: InfoWindow(
                                  title: 'Current Location',
                                  snippet: adresseController.text,
                                ),
                              ),
                            },
                          ),
                        )),
                    SizedBox(
                      height: 8,
                    ),
                    Container(
                        margin: EdgeInsets.symmetric(vertical: 8.0),
                        padding: EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(translate("Photo recto de la CIN", AllArabic,
                                AllEnglish)),
                            SizedBox(
                              width: 20,
                            ),
                            GestureDetector(
                              onTap: () => _getImage(0, true),
                              child: Container(
                                  //    width: 100,
                                  margin: EdgeInsets.all(8.0),
                                  child: CINfront != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                          child: CINfront!.path.endsWith(
                                                  '.pdf') // Check if it's a PDF
                                              ? Container(
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width -
                                                      250,
                                                  child: Text(
                                                    '${CINfront!.path.split('/').last}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.red,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                )
                                              : Container(
                                                  height: 100,
                                                  width: 100,
                                                  child: Image.file(
                                                    CINfront!,
                                                    fit: BoxFit.cover,
                                                  )),
                                        )
                                      : Container(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10, horizontal: 12),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[200],
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: Icon(
                                              Icons.image_outlined,
                                              size: 20,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        )),
                            ),
                          ],
                        )),
                    Container(
                        margin: EdgeInsets.symmetric(vertical: 8.0),
                        padding: EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(translate("Photo verso de la CIN", AllArabic,
                                AllEnglish)),
                            SizedBox(
                              width: 20,
                            ),
                            GestureDetector(
                              onTap: () => _getImage(1, true),
                              child: Container(
                                  //    width: 100,
                                  margin: EdgeInsets.all(8.0),
                                  child: CINback != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                          child: CINback!.path.endsWith(
                                                  '.pdf') // Check if it's a PDF
                                              ? Container(
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width -
                                                      250,
                                                  child: Text(
                                                    '${CINback!.path.split('/').last}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.red,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                )
                                              : Container(
                                                  height: 100,
                                                  width: 100,
                                                  child: Image.file(
                                                    CINback!,
                                                    fit: BoxFit.cover,
                                                  )),
                                        )
                                      : Container(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10, horizontal: 12),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[200],
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: Icon(
                                              Icons.image_outlined,
                                              size: 20,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        )),
                            ),
                          ],
                        )),
                    Container(
                        margin: EdgeInsets.symmetric(vertical: 8.0),
                        padding: EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(translate(
                                "Photo de profil", AllArabic, AllEnglish)),
                            SizedBox(
                              width: 20,
                            ),
                            GestureDetector(
                              onTap: () => _getImage(2, false),
                              child: Container(
                                  //    width: 100,
                                  margin: EdgeInsets.all(8.0),
                                  child: Profilepicture != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                          child: Profilepicture!.path.endsWith(
                                                  '.pdf') // Check if it's a PDF
                                              ? Container(
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width -
                                                      250,
                                                  child: Text(
                                                    '${Profilepicture!.path.split('/').last}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.red,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                )
                                              : Container(
                                                  height: 100,
                                                  width: 100,
                                                  child: Image.file(
                                                    Profilepicture!,
                                                    fit: BoxFit.cover,
                                                  )),
                                        )
                                      : Container(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 10, horizontal: 12),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[200],
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                spreadRadius: 2,
                                                blurRadius: 5,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: Icon(
                                              Icons.image_outlined,
                                              size: 20,
                                              color: Colors.grey[500],
                                            ),
                                          ),
                                        )),
                            ),
                          ],
                        )),
                    if (Categorie != null && Categorie!.label == "Livraison")
                      Container(
                          margin: EdgeInsets.symmetric(vertical: 8.0),
                          padding: EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(translate("Photo de la carte grise",
                                  AllArabic, AllEnglish)),
                              SizedBox(
                                width: 20,
                              ),
                              GestureDetector(
                                onTap: () => _getImage(3, true),
                                child: Container(
                                    //    width: 100,
                                    margin: EdgeInsets.all(8.0),
                                    child: cartegris != null
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            child: cartegris!.path.endsWith(
                                                    '.pdf') // Check if it's a PDF
                                                ? Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width -
                                                            250,
                                                    child: Text(
                                                      '${cartegris!.path.split('/').last}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.red,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  )
                                                : Container(
                                                    height: 100,
                                                    width: 100,
                                                    child: Image.file(
                                                      cartegris!,
                                                      fit: BoxFit.cover,
                                                    )),
                                          )
                                        : Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 10, horizontal: 12),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.grey
                                                      .withOpacity(0.3),
                                                  spreadRadius: 2,
                                                  blurRadius: 5,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Center(
                                              child: Icon(
                                                Icons.image_outlined,
                                                size: 20,
                                                color: Colors.grey[500],
                                              ),
                                            ),
                                          )),
                              ),
                            ],
                          )),
                    if (Categorie != null && Categorie!.label == "Livraison")
                      Container(
                          margin: EdgeInsets.symmetric(vertical: 8.0),
                          padding: EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(translate("Photo du permis de conduire",
                                  AllArabic, AllEnglish)),
                              SizedBox(
                                width: 20,
                              ),
                              GestureDetector(
                                onTap: () => _getImage(4, true),
                                child: Container(
                                    //    width: 100,
                                    margin: EdgeInsets.all(8.0),
                                    child: permi != null
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            child: permi!.path.endsWith(
                                                    '.pdf') // Check if it's a PDF
                                                ? Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width -
                                                            250,
                                                    child: Text(
                                                      '${permi!.path.split('/').last}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.red,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  )
                                                : Container(
                                                    height: 100,
                                                    width: 100,
                                                    child: Image.file(
                                                      permi!,
                                                      fit: BoxFit.cover,
                                                    )),
                                          )
                                        : Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 10, horizontal: 12),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius:
                                                  BorderRadius.circular(12.0),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.grey
                                                      .withOpacity(0.3),
                                                  spreadRadius: 2,
                                                  blurRadius: 5,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Center(
                                              child: Icon(
                                                Icons.image_outlined,
                                                size: 20,
                                                color: Colors.grey[500],
                                              ),
                                            ),
                                          )),
                              ),
                            ],
                          )),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    Row(
                      children: [
                        Checkbox(
                          activeColor: Color(0xFF005187),
                          value: instantane,
                          onChanged: (value) {
                            setState(() {
                              instantane = value!;
                            });
                          },
                        ),
                        Text(
                          translate(
                              'Candidature Instantanée', AllArabic, AllEnglish),
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ]),
                SizedBox(
                  height: size.height * 0.02,
                ),
                Row(
                  children: [
                    Checkbox(
                      activeColor: Color(0xFF005187),
                      value: acceptConditions,
                      onChanged: (value) {
                        setState(() {
                          acceptConditions = value!;
                        });
                      },
                    ),
                    Text(
                      translate("J'accepte les conditions", signup_arabic,
                          signup_english),
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                SizedBox(
                  width: 10,
                  height: 15,
                ),
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all(const Color(0xFF005187)),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    minimumSize:
                        MaterialStateProperty.all(Size(double.infinity, 50)),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      if (client == true) {
                        await save_user();
                      } else {
                        await save_prestataire();
                      }
                    } else {}
                  },
                  child: Text(
                    translate('S\'inscrire', signup_arabic, signup_english),
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                SizedBox(
                  height: size.height * 0.02,
                ),
                /* OutlinedButton(
                  onPressed: () {
                    // Implement Google authentication logic
                  },
                  style: ButtonStyle(
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'Assets/download-removebg-preview (26).png',
                        height: 24,
                        width: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        selectedLanguage == "English"
                            ? translate(
                                'S\'inscrire avec Google', signup_arabic , signup_english)
                            : selectedLanguage == "Arabic"
                                ? translate(
                                    'S\'inscrire avec Google', signup_arabic)
                                : 'S\'inscrire avec Google',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),*/
                SizedBox(
                  height: size.height * 0.03,
                ),
                Center(
                    child: GestureDetector(
                  onTap: () async {
                    nameController.clear();
                    phoneController.clear();
                    emailController.clear();
                    passwordController.clear();
                    confirmPasswordController.clear();
                    _formKey.currentState?.reset();
                    if (widget.comes) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => LoginView(comes: false)),
                      );
                    }
                  },
                  child: RichText(
                    text: TextSpan(
                      text: translate(
                          'Déjà un compte?', signup_arabic, signup_english),
                      style: TextStyle(fontSize: 16, color: Colors.black),
                      children: [
                        TextSpan(
                          text: translate(
                              "Se connecter", signup_arabic, signup_english),
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF005187),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
                const SizedBox(
                  height: 20,
                )
              ],
            ),
          ),
        ),
        SizedBox(
          height: MediaQuery.of(context).viewInsets.bottom,
        )
      ],
    );
  }

  Future<void> save_user() async {
    if (nameController.text.length > 2 &&
        prenameController.text.length > 2 &&
        phoneController.text.length > 8 &&
        passwordController.text.length > 4) {
      String? preName = prenameController.text;
      String? newName = nameController.text;
      String? Email = emailController.text;
      String? newPhone = phoneController.text;
      String? newPassword = passwordController.text;
      String url = 'https://app.aircub.ma/api/register';

      Map<String, String> body;

      body = {
        "firstname": preName,
        "lastname": newName,
        "tel": newPhone,
        "email": Email,
        "password": newPassword,
      };

      print(url);
      body.forEach((key, value) {
        print('$key: $value');
      });
      try {
        final response = await http.post(
          Uri.parse(url),
          body: body,
        );
        print(response.body);

        if (response.statusCode == 201 ||
            response.statusCode == 200 ||
            response.statusCode == 200 ||
            response.statusCode == 201) {
          Map<String, dynamic> data = json.decode(response.body);

          String tokenFromResponse = data['token'];
          if (client == false) {
            data = data['prestataire'];
          } else {
            data = data['user'];
          }
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString('time', DateTime.now().toString().substring(0, 10));

          print('Before saving to SharedPreferences:');
          print('authToken: $tokenFromResponse');
          print('name: $newName');
          print('email: $Email');
          print('phone: $newPhone');
          print('id: ${data['id']}');
          print('password: $newPassword');
          prefs.setString('authToken', tokenFromResponse);
          prefs.setString('firstname', preName);
          prefs.setString('lastname', newName);
          prefs.setString('email', Email);
          prefs.setString('phone', newPhone);
          prefs.setString('id', data['id'].toString());
          prefs.setString('password', newPassword);
          print("API call successful");
          nameController.clear();
          phoneController.clear();
          emailController.clear();
          passwordController.clear();
          confirmPasswordController.clear();
          _formKey.currentState?.reset();
          if (widget.comes) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MyHomePage()),
            );
          }
        } else {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            position: Alignment.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text('${response.body}'),
            onDismiss: () {},
          ).show(context);
          print(
              "API call failed with status code  ${response.statusCode} : ${response.body}");
        }
      } catch (e) {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text("Error during API call: $e"),
          onDismiss: () {},
        ).show(context);
        print("Error during API call: $e");
      }
    } else {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: const Text('verify feilds codition'),
        onDismiss: () {},
      ).show(context);
    }
  }

  Future<void> save_prestataire() async {
    if (nameController.text.length > 2 &&
        prenameController.text.length > 2 &&
        phoneController.text.length > 8 &&
        passwordController.text.length > 4) {
      String? preName = prenameController.text;
      String? newName = nameController.text;
      String? Email = emailController.text;
      String? newPhone = phoneController.text;
      String? newPassword = passwordController.text;
      String url = 'https://app.aircub.ma/api/register-seller';

      Map<String, String> body;

      body = {
        "firstname": preName,
        "lastname": newName,
        "tel": newPhone,
        "email": Email,
        "password": newPassword,
        "city": selectedcity!.id.toString(),
        "specialite": Categorie!.id.toString(),
        "metier": Metier!.id.toString(),
      };

      print(url);
      body.forEach((key, value) {
        print('$key: $value');
      });
      try {
        final response = await http.post(
          Uri.parse(url),
          body: body,
        );
        print(response.body);

        if (response.statusCode == 201 ||
            response.statusCode == 200 ||
            response.statusCode == 200 ||
            response.statusCode == 201) {
          Map<String, dynamic> data = json.decode(response.body);

          String tokenFromResponse = data['token'];
          if (client == false) {
            data = data['prestataire'];
          } else {
            data = data['user'];
          }
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString('time', DateTime.now().toString().substring(0, 10));

          print('Before saving to SharedPreferences:');
          print('authToken: $tokenFromResponse');
          print('name: $newName');
          print('email: $Email');
          print('phone: $newPhone');
          print('id: ${data['id']}');
          print('password: $newPassword');
          prefs.setString('authToken', tokenFromResponse);
          prefs.setString('firstname', preName);
          prefs.setString('lastname', newName);
          prefs.setString('email', Email);
          prefs.setString('phone', newPhone);
          prefs.setString('id', data['id'].toString());
          prefs.setString('password', newPassword);
          print("API call successful");
          nameController.clear();
          phoneController.clear();
          emailController.clear();
          passwordController.clear();
          confirmPasswordController.clear();
          _formKey.currentState?.reset();
          if (widget.comes) {
            Navigator.pop(context);
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MyHomePage()),
            );
          }
        } else {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            position: Alignment.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text('${response.body}'),
            onDismiss: () {},
          ).show(context);
          print(
              "API call failed with status code  ${response.statusCode} : ${response.body}");
        }
      } catch (e) {
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          position: Alignment.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text("Error during API call: $e"),
          onDismiss: () {},
        ).show(context);
        print("Error during API call: $e");
      }
    } else {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        position: Alignment.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: const Text('verify feilds codition'),
        onDismiss: () {},
      ).show(context);
    }
  }
}
