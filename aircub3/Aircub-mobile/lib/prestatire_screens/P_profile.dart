import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aircub/models/Client/city.dart';
import 'package:aircub/prestatire_screens/Drawer_prestatire.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;

import '../models/Client/categories.dart';
import '../transition/drawer_tr.dart';

class PrestataireProfile extends StatefulWidget {
  @override
  _PrestataireProfileState createState() => _PrestataireProfileState();
}

class _PrestataireProfileState extends State<PrestataireProfile> {
  Map<String, dynamic> apiResponse = {};
  PrestataireData pres = PrestataireData();
  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/prestataire';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },
//  body: jsonEncode(requestBody),
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Reservation successful');
      apiResponse = jsonDecode(response.body);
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
    pres.specialiteId = (apiResponse['specialite_id'] ?? '').toString();
    pres.specialiteFR =
        apiResponse['specialite']?['label_fr']?.toString() ?? '';
    pres.specialiteAR =
        apiResponse['specialite']?['label_ar']?.toString() ?? '';
    pres.specialiteEN =
        apiResponse['specialite']?['label_en']?.toString() ?? '';

    pres.fullName = (apiResponse['firstname'] ?? '') +
        " " +
        (apiResponse['lastname'] ?? '');

    pres.email = apiResponse['email'] ?? '';
    pres.adresse = apiResponse['adresse'] ?? '';
    pres.tel = apiResponse['tel'] ?? '';
    pres.availability = apiResponse['availability'].toString() != "null"
        ? apiResponse['availability'].toString()
        : "";
    pres.createdAt = apiResponse['created_at'] == null
        ? ''
        : apiResponse['created_at'].toString().substring(0, 10);

    pres.zip = apiResponse['zip'] ?? '';
    pres.villeId = (apiResponse['ville_id'] ?? '').toString();
    pres.villFR = apiResponse['ville']?['label_fr']?.toString() ?? '';
    pres.villAR = apiResponse['ville']?['label_ar']?.toString() ?? '';
    pres.villEN = apiResponse['ville']?['label_en']?.toString() ?? '';

    pres.title = apiResponse['title'] ?? '';
    pres.pubTel = apiResponse['pubtel'] ?? '';
    pres.pubEmail = apiResponse['pubemail'] ?? '';
    pres.description = apiResponse['description'] ?? '';
    pres.Metier_id = (apiResponse['metier_id'] ?? '').toString();
    pres.Metier_FR = apiResponse['metier']?['label_fr']?.toString() ?? '';
    pres.Metier_AR = apiResponse['metier']?['label_ar']?.toString() ?? '';
    pres.Metier_EN = apiResponse['metier']?['label_en']?.toString() ?? '';
    pres.intent = apiResponse['instant'] == 1;
    pres.compteNom =
        apiResponse['compte'] != null ? apiResponse['compte']['nom'] ?? '' : '';
    pres.compteNomBanque = apiResponse['compte'] != null
        ? apiResponse['compte']['nom_banque'] ?? ''
        : '';
    pres.compteRib =
        apiResponse['compte'] != null ? apiResponse['compte']['rib'] ?? '' : '';
    pres.compteSwift = apiResponse['compte'] != null
        ? apiResponse['compte']['swift'] ?? ''
        : '';
    pres.price = (apiResponse['price'] ?? '').toString();
    List<costumiamge> originalUrls = [];

    List<dynamic> mediaList = apiResponse['media'] as List<dynamic>;

    for (var media in mediaList) {
      if (media['collection_name'] == "gallery") {
        originalUrls.add(costumiamge(
            originalid: media['id'].toString(),
            url: media['original_url'] as String,
            id: media['id'].toString()));
      }
    }

    pres.images = originalUrls;
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    updatePrestataire();
    _loadLanguage();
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF005187),
        title: Text(translate('Page de profil', AllArabic, AllEnglish)),
        centerTitle: true,
      ),
      drawer: PrestataireDrawer(currentPage: 1),
      body: ProfileTabs(
          prestataireData: pres, updatePrestataire: updatePrestataire),
    );
  }
}

// ignore: must_be_immutable
class ProfileTabs extends StatefulWidget {
  final PrestataireData prestataireData;
  Function updatePrestataire;
  ProfileTabs({required this.prestataireData, required this.updatePrestataire});

  @override
  _ProfileTabsState createState() => _ProfileTabsState();
}

class _ProfileTabsState extends State<ProfileTabs>
    with SingleTickerProviderStateMixin {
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

  late TabController _tabController;
  String test = '';
  @override
  void initState() {
    super.initState();
    _loadLanguage();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 15,
        ),
        UserProfile(),
        TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          indicatorColor: Color(0xFF005187),
          indicatorWeight: 2.0,
          // indicatorSize: TabBarIndicatorSize.label,
          unselectedLabelStyle: TextStyle(color: Colors.black),
          isScrollable: true, // Make the TabBar horizontally scrollable
          tabs: [
            Tab(
              text: translate('Information', AllArabic, AllEnglish),
            ),
            Tab(
              text: translate('Mise à jour', AllArabic, AllEnglish),
            ),
            Tab(
              text:
                  translate('Informations personnelles', AllArabic, AllEnglish),
            ),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              InfoTab1(
                  prestataire: widget.prestataireData,
                  updatePrestataire: widget.updatePrestataire),
              UpdateTab(
                  prestataire: widget.prestataireData,
                  updatePrestataire: widget.updatePrestataire),
              InfoTab3(
                  prestataire: widget.prestataireData,
                  updatePrestataire: widget.updatePrestataire),
            ],
          ),
        ),
      ],
    );
  }
}

class UserProfile extends StatefulWidget {
  @override
  _UserProfileState createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  String full_name = '';

  late SharedPreferences _prefs;
  String selectedLanguage = '';
  String email = '';
  String image = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
      full_name = (_prefs.getString('firstname') ?? '') +
          " " +
          (_prefs.getString('lastname') ?? '');
      image = _prefs.getString('image').toString();
      email = _prefs.getString('email').toString();
    });
    print(image);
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
    super.initState();
    _loadLanguage();
  }

  Future<void> pickAndEncodeImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      Uint8List _imageBytes = await pickedFile.readAsBytes();
      String _base64Image = base64Encode(_imageBytes);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? authToken = "Bearer " + prefs.getString('authToken').toString();
      print(_base64Image);
      try {
        SharedPreferences prefs = await SharedPreferences.getInstance();

        final response = await http.post(
            Uri.parse('https://app.aircub.ma/api/client/client/photo'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': authToken
            },
            body: jsonEncode({"profile": _base64Image}));
        print(response.body);
        if (response.statusCode == 200 || response.statusCode == 201) {
          setState(() {
            image = jsonDecode(response.body)["imageUrl"];
          });
          prefs.setString('image', image);
        } else {
          print('Error 9: ${response.statusCode}');
        }
      } catch (error) {
        print('Error 8: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        GestureDetector(
            onTap: () async {
              pickAndEncodeImage();
            },
            child: CircleAvatar(
              radius: 40,
              backgroundColor:
                  Colors.white, // Adjust the avatar background color
              child: ClipOval(
                child: Image.network(
                  image,
                  width: 80, // Set the width to control the size of the image
                  height: 80, // Set the height to control the size of the image
                  fit: BoxFit.cover, // Adjust the BoxFit property as needed
                ),
              ),
            )),
        Column(
          children: [
            Text(full_name, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text(email, style: TextStyle(color: Colors.grey)),
          ],
          mainAxisAlignment: MainAxisAlignment.center,
        ),
        SizedBox(height: 20),
      ],
    );
  }
}

// ignore: must_be_immutable
class InfoTab1 extends StatefulWidget {
  final PrestataireData prestataire;
  Function updatePrestataire;
  InfoTab1({required this.prestataire, required this.updatePrestataire});
  @override
  _InfoTab1State createState() => _InfoTab1State();
}

class _InfoTab1State extends State<InfoTab1> {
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    double size = MediaQuery.of(context).size.width;
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xFF005187)),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              children: [
                _buildSectionTitle(
                    translate(
                        'Informations personnelles', AllArabic, AllEnglish),
                    Icons.person),
                _buildInfoRow(
                    translate('Spécialité', AllArabic, AllEnglish),
                    selectedLanguage == 'Arabic'
                        ? widget.prestataire.specialiteAR
                        : selectedLanguage == 'English'
                            ? widget.prestataire.specialiteEN
                            : widget.prestataire.specialiteFR,
                    size),
                _buildInfoRow(
                    translate('Metier', AllArabic, AllEnglish),
                    selectedLanguage == 'Arabic'
                        ? widget.prestataire.Metier_AR
                        : selectedLanguage == 'English'
                            ? widget.prestataire.Metier_EN
                            : widget.prestataire.Metier_FR,
                    size),
                _buildInfoRow(
                  translate('Nom', AllArabic, AllEnglish),
                  '${widget.prestataire.fullName}',
                  size,
                ),
                _buildInfoRow(translate('Email', AllArabic, AllEnglish),
                    widget.prestataire.email, size),
                _buildInfoRow(translate('Adresse', AllArabic, AllEnglish),
                    widget.prestataire.adresse, size),
                _buildInfoRow(translate('Telephone', AllArabic, AllEnglish),
                    widget.prestataire.tel, size),
                _buildInfoRow(translate('Disponibilité', AllArabic, AllEnglish),
                    widget.prestataire.availability, size),
                _buildInfoRow(
                  translate('Date de Creation', AllArabic, AllEnglish),
                  widget.prestataire.createdAt,
                  size,
                ),
              ],
            ),
          ),
          /*  SizedBox(
            height: 20,
          ),
          Container(
            padding: EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xFF005187)),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              children: [
                _buildSectionTitle(
                    translate('Informations Public', AllArabic, AllEnglish),
                    Icons.public),
                _buildInfoRow(translate('Code postal', AllArabic, AllEnglish),
                    widget.prestataire.zip, size),
                _buildInfoRow(
                  translate('Ville', AllArabic, AllEnglish),
                  selectedLanguage == 'Arabic'
                      ? widget.prestataire.villAR
                      : selectedLanguage == 'English'
                          ? widget.prestataire.villEN
                          : widget.prestataire.villFR,
                  size,
                ),
                _buildInfoRow(translate('Titre', AllArabic, AllEnglish),
                    widget.prestataire.title, size),
                _buildInfoRow(
                  translate('Téléphone Public', AllArabic, AllEnglish),
                  widget.prestataire.pubTel,
                  size,
                ),
                _buildInfoRow(
                  translate('Courriel public', AllArabic, AllEnglish),
                  widget.prestataire.pubEmail,
                  size,
                ),
                _buildInfoRow(
                  translate('Description', AllArabic, AllEnglish),
                  widget.prestataire.description,
                  size,
                ),
              ],
            ),
          ),*/
          SizedBox(
            height: 20,
          ),
          Container(
            padding: EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              border: Border.all(color: Color(0xFF005187)),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              children: [
                _buildSectionTitle(
                    translate('Coordonnées bancaires', AllArabic, AllEnglish),
                    Icons.account_balance),
                _buildInfoRow(
                  translate('Nom', AllArabic, AllEnglish),
                  widget.prestataire.compteNom,
                  size,
                ),
                _buildInfoRow(
                  translate('Nom de la banque', AllArabic, AllEnglish),
                  widget.prestataire.compteNomBanque,
                  size,
                ),
                _buildInfoRow(
                  translate('RIB', AllArabic, AllEnglish),
                  widget.prestataire.compteRib,
                  size,
                ),
                _buildInfoRow(
                  translate('Swift', AllArabic, AllEnglish),
                  widget.prestataire.compteSwift,
                  size,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, double size) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: selectedLanguage == "Arabic"
            ? [
                Container(
                  width: size * 0.4,
                  child: Text(
                    value,
                    maxLines: 2,
                    textDirection: selectedLanguage == "Arabic"
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                  ),
                ),
                Container(
                  width: size * 0.4,
                  child: Text(
                    label + ':',
                    style: TextStyle(fontWeight: FontWeight.bold),
                    textDirection: selectedLanguage == "Arabic"
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                  ),
                ),
              ]
            : [
                Container(
                  width: size * 0.4,
                  child: Text(
                    label + ':',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  width: size * 0.4,
                  child: Text(
                    value,
                    maxLines: 2,
                  ),
                ),
              ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData iconData) {
    return Padding(
      padding: EdgeInsets.only(right: 16, left: 16, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            iconData,
            color: Color(0xFF005187),
          ),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF005187),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: must_be_immutable
class UpdateTab extends StatefulWidget {
  final PrestataireData prestataire;
  Function updatePrestataire;
  UpdateTab({required this.prestataire, required this.updatePrestataire});
  @override
  _UpdateTabState createState() => _UpdateTabState();
}

class _UpdateTabState extends State<UpdateTab>
    with SingleTickerProviderStateMixin {
  late GoogleMapController mapController;
  LatLng currentPosition = LatLng(35.7595, -5.8330);

  List<TextEditingController> _textFieldController = [TextEditingController()];
  String inclus = '';
  int nbr_widgets = 0;

  List<TextEditingController> _textFieldController2 = [TextEditingController()];
  String inclus2 = '';
  int nbr_widgets2 = 0;

  TextEditingController specialiteController = TextEditingController();
  TextEditingController MetierController = TextEditingController();
  TextEditingController nomController = TextEditingController();
  TextEditingController prenomController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController adresseController = TextEditingController();
  TextEditingController telephoneController = TextEditingController();
  TextEditingController disponibiliteController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController zipController = TextEditingController();
  TextEditingController villeController = TextEditingController();
  TextEditingController publicTelephoneController = TextEditingController();
  TextEditingController publicEmailController = TextEditingController();
  TextEditingController PriceController = TextEditingController();
  List<City> moroccanCities = [];
  City? selectedcity;
  @override
  void dispose() {
    // Dispose of the TextEditingControllers when the widget is disposed
    specialiteController.dispose();
    nomController.dispose();
    emailController.dispose();
    adresseController.dispose();
    telephoneController.dispose();
    disponibiliteController.dispose();
    descriptionController.dispose();
    zipController.dispose();
    villeController.dispose();
    publicTelephoneController.dispose();
    publicEmailController.dispose();
    super.dispose();
  }

  String specialiteId = '';
  String fullName = '';
  String email = '';
  String adresse = '';
  String tel = '';
  String availability = '';
  String createdAt = '';
  String zip = '';
  String villeId = '';
  String title = '';
  String pubTel = '';
  String pubEmail = '';
  String description = '';
  List<Category> allCategories = [];
  Category? Categorie;
  Category? Metier;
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
              Categorie = allCategories.firstWhere(
                (city) => city.id.toString() == widget.prestataire.specialiteId,
                orElse: () => Category(
                  id: -1,
                  label: 'Category 1',
                  labelAR: 'فئة 1',
                  labelEN: 'Category 1',
                  img: 'image_url_1',
                  selected: false,
                  subcatid: [11, 12, 13],
                  subcatlabel: [
                    'Subcategory 1.1',
                    'Subcategory 1.2',
                    'Subcategory 1.3'
                  ],
                  subcatlabelAR: [
                    'فئة فرعية 1.1',
                    'فئة فرعية 1.2',
                    'فئة فرعية 1.3'
                  ],
                  subcatlabelEN: [
                    'Subcategory 1.1',
                    'Subcategory 1.2',
                    'Subcategory 1.3'
                  ],
                  subcatimg: [
                    'sub_image_url_11',
                    'sub_image_url_12',
                    'sub_image_url_13'
                  ],
                  subcatselected: [false, false, false],
                ),
              );
              if (Categorie != null && Categorie!.id == -1) {
                Categorie = null;
              } else {
                List_metier = [];
                fetchmetier(Categorie!.id);

                setState(() {
                  specialiteController.text = Categorie!.id.toString();
                });
              }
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
        print(widget.prestataire.villeId + " aaaaaaaaaaaa");
        setState(() {
          moroccanCities = cities;
          selectedcity = cities.firstWhere(
              (city) => city.id.toString() == widget.prestataire.villeId,
              orElse: () => City(
                    id: -1,
                    name: 'Default City',
                    imageUrl: '',
                    nameAR: '',
                    nameEN: '',
                  ));
          if (selectedcity != null && selectedcity!.id == -1) {
            selectedcity = null;
          }
        });
      } else {
        print('Error 1 : ${response.statusCode}');
      }
    } catch (error) {
      print('Error 2 : $error');
    }
  }

  String compteNom = '';
  String compteNomBanque = '';
  String compteRib = '';
  String compteSwift = '';
  Future<void> updatePrestataireprive() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/private_Prestataire';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? Nom = nomController.text;
    String? Prenom = prenomController.text;
    print("//////////////////////////////////////////////////");
    print("ssssssssssssssssssssssssssssssssssss" +
        currentPosition.latitude.toString());
    Map<String, dynamic> requestBody = {
      "firstname": Nom,
      "lastname": Prenom,
      "tel": telephoneController.text,
      "email": emailController.text,
      "adresse": adresseController.text,
      "specialite_id": specialiteController.text,
      "metier_id": MetierController.text,
      'instant': rememberMe,
      // "coordinates": {
      "latitude": currentPosition.latitude.toString(),
      "longitude": currentPosition.longitude.toString()
      //},
    };
    prefs.setString('firstname', Nom);

    prefs.setString('lastname', Prenom);

    prefs.setString('email', emailController.text);

    prefs.setString('phone', telephoneController.text);

    requestBody.forEach((key, value) {
      print('$key: $value');
    });
    print(
        "*********************************************************************");

    final http.Response response = await http.put(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },
      body: jsonEncode(requestBody),
    );
    jsonDecode(response.body).forEach((key, value) {
      print('$key: $value');
    });
    print("//////////////////////////////////////////////////");

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Reservation successful');
      ElegantNotification.success(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Success'),
        description: const Text('mise a our sucess'),
        onDismiss: () {},
      ).show(context);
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
    widget.updatePrestataire();
  }

  callallfunctions() async {
    updatePrestatairepublic();
    for (int index = 0; index < 5; index++) {
      var image = images[index];
      print(image.id.toString());
      if (image.id == '-3') {
        await deleteImage(image.originalid);
      } else if (image.id == '-2') {
        await deleteImage(image.originalid);
        await addImage(_images[index]);
      } else if (image.id == '-4') {
        await addImage(_images[index]);
      }
    }
  }

  Future<void> deleteImage(String imageId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    try {
      final response = await http.delete(
        Uri.parse('https://app.aircub.ma/api/prestataire/images/$imageId'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': '$authToken',
        },
      );
      print(imageId);
      print(authToken);
      print("//////////////////////////////////////////");
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200) {
        print('Image deleted successfully');
      } else {
        print('Failed to delete image: ${response.statusCode}');
      }
    } catch (error) {
      print('Error deleting image: $error');
    }
  }

  Future<void> updateImage(File? imageUrl, String id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Uint8List _imageBytes = await imageUrl!.readAsBytes();
    String _base64Image = base64Encode(_imageBytes);
    try {
      final response = await http.put(
        Uri.parse('https://app.aircub.ma/api/prestataire/images/$id'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': '$authToken',
        },
        body: jsonEncode({'image': _base64Image}),
      );
      print(id);
      print(authToken);
      print("//////////////////////////////////////////");
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200) {
        print('Image updated successfully');
      } else {
        print('Failed to update image: ${response.statusCode}');
      }
    } catch (error) {
      print('Error updating image: $error');
    }
  }

  Future<void> addImage(File? imageUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    Uint8List _imageBytes = await imageUrl!.readAsBytes();
    String _base64Image = base64Encode(_imageBytes);
    try {
      final response = await http.post(
        Uri.parse('https://app.aircub.ma/api/prestataire/images'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': '$authToken',
        },
        body: jsonEncode({'image': _base64Image}),
      );
      print("//////////////////////////////////////////");
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200) {
        print('Image added successfully');
      } else {
        print('Failed to add image: ${response.statusCode}');
      }
    } catch (error) {
      print('Error adding image: $error');
    }
  }

  Future<void> updatePrestatairepublic() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/prestataire/update';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    String aventage = "";
    for (TextEditingController a in _textFieldController2) {
      if (a.text != '') {
        aventage = aventage + " , " + a.text;
      }
    }
    List<String> inclu = [];
    for (TextEditingController a in _textFieldController) {
      if (a.text != '') {
        inclu.add(a.text);
      }
    }
    Map<String, dynamic> requestBody = {
      "description": descriptionController.text,
      "zip": zipController.text,
      "pubtel": publicTelephoneController.text,
      "pubemail": publicEmailController.text,
      "ville_id": selectedcity == null ? '' : selectedcity!.id.toString(),
      "avantage": aventage,
      "inclus": inclu,
      "price": PriceController.text,
    };
    requestBody.forEach((key, value) {
      print('$key: $value');
    });
    final http.Response response = await http.put(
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
        description: const Text('mise a our sucess'),
        onDismiss: () {},
      ).show(context);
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
    widget.updatePrestataire();
  }

  Future<void> getdata() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/prestataire';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    final http.Response response = await http.get(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },
    );
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Reservation successful');
      // parsedata(apiResponse);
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

  List<costumiamge> images = [];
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

  List<File?> _images = List.generate(5, (_) => null);
  bool rememberMe = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();

    specialiteController.text = widget.prestataire.specialiteId;
    nomController.text = widget.prestataire.fullName.split(' ')[0];
    prenomController.text = widget.prestataire.fullName.split(' ')[1];
    emailController.text = widget.prestataire.email;
    adresseController.text = widget.prestataire.adresse;
    telephoneController.text = widget.prestataire.tel;
    disponibiliteController.text = widget.prestataire.availability;
    zipController.text = widget.prestataire.zip;
    villeController.text = widget.prestataire.villeId;
    title = widget.prestataire.title;
    publicTelephoneController.text = widget.prestataire.pubTel;
    publicEmailController.text = widget.prestataire.pubEmail;
    descriptionController.text = widget.prestataire.description;
    rememberMe = widget.prestataire.intent;
    PriceController.text = widget.prestataire.price;
    images = (widget.prestataire.images);
    while (images.length < 5) {
      images.add(costumiamge(id: '-1', url: '', originalid: '-1'));
    }
    getCities();
    getCategories();
    getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    // Check if permission is granted
    if (!(await Permission.locationWhenInUse.isGranted)) {
      // Request permission if not granted
      var permissionStatus = await Permission.locationWhenInUse.request();
      if (permissionStatus != PermissionStatus.granted) {
        // Handle case where permission is denied
        print('Location permission is required.');
        return;
      }
    }

    // Get current position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      currentPosition = LatLng(position.latitude, position.longitude);
    });

    // Animate camera to current position
    mapController
        .animateCamera(CameraUpdate.newLatLngZoom(currentPosition, 13));

    // Get address from coordinates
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

  Future<void> _getImage(int index) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    _images[index] = null;
    images[index].url = images[index].id;
    images[index].id = '-3';
    if (pickedFile != null) {
      setState(() {
        print("chaning image on index $index");
        _images[index] = File(pickedFile.path);

        images[index].url = '';
        images[index].id = images[index].id == '-1' ? '-4' : '-2';
      });
    }
  }

  bool loading = true;
  List<Category> List_metier = [];

  Future<void> fetchmetier(int met) async {
    final response = await http
        .get(Uri.parse('https://app.aircub.ma/api/metiers-by-category/${met}'));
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
        Metier = List_metier.firstWhere(
          (city) => city.id.toString() == widget.prestataire.Metier_id,
          orElse: () => Category(
            id: -1,
            label: 'Category 1',
            labelAR: 'فئة 1',
            labelEN: 'Category 1',
            img: 'image_url_1',
            selected: false,
            subcatid: [11, 12, 13],
            subcatlabel: [
              'Subcategory 1.1',
              'Subcategory 1.2',
              'Subcategory 1.3'
            ],
            subcatlabelAR: ['فئة فرعية 1.1', 'فئة فرعية 1.2', 'فئة فرعية 1.3'],
            subcatlabelEN: [
              'Subcategory 1.1',
              'Subcategory 1.2',
              'Subcategory 1.3'
            ],
            subcatimg: [
              'sub_image_url_11',
              'sub_image_url_12',
              'sub_image_url_13'
            ],
            subcatselected: [false, false, false],
          ),
        );
        if (Metier != null && Metier!.id == -1) {
          Metier = null;
        } else {
          MetierController.text = Metier!.id.toString();
        }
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

  @override
  Widget build(BuildContext context) {
    double size = MediaQuery.of(context).size.width;
    return DefaultTabController(
        length: 2,
        child: Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(children: [
              Container(
                height: 50,
                // margin: EdgeInsets.symmetric(horizontal: 16.0),
                padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: TabBar(
                  tabs: [
                    Tab(
                      icon: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person,
                            size: 20,
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            translate("Privé", AllArabic, AllEnglish),
                          ),
                        ],
                      ),
                    ),
                    Tab(
                      icon: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.public,
                            size: 20,
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            translate("Public", AllArabic, AllEnglish),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                ),
              ),
              SizedBox(
                  height: 16), // Add some spacing between TabBar and TabBarView
              SizedBox(
                height: MediaQuery.of(context).size.height -
                    350, // Adjust height based on your requirements
                child: TabBarView(
                  children: [
                    SingleChildScrollView(
                        child: Center(
                            child: Container(
                                // padding: EdgeInsets.all(16.0),
                                child: Column(children: [
                      Center(
                        key:
                            ValueKey(translate('Compt', AllArabic, AllEnglish)),
                        child: Container(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              children: [
                                /*   selectedLanguage == "Arabic"
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Container(
                                              height: 60,
                                              child: DropdownButtonFormField<
                                                  Category>(
                                                decoration: InputDecoration(
                                                  labelText: translate(
                                                      'Spécialité',
                                                      AllArabic,
                                                      AllEnglish),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                ),
                                                value: Categorie,
                                                items: allCategories.map<
                                                    DropdownMenuItem<Category>>(
                                                  (Category value) {
                                                    return DropdownMenuItem<
                                                        Category>(
                                                      value: value,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal:
                                                                    8.0),
                                                        child: Text(
                                                          selectedLanguage ==
                                                                  "English"
                                                              ? value.labelEN
                                                              : selectedLanguage ==
                                                                      "Arabic"
                                                                  ? value
                                                                      .labelAR
                                                                  : value.label,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ).toList(),
                                                onChanged: (Category? value) {
                                                  List_metier = [];
                                                  fetchmetier(value!.id);

                                                  setState(() {
                                                    specialiteController.text =
                                                        value.id.toString();
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                          Container(
                                            width: size * 0.3,
                                            child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    translate(
                                                            'Spécialité',
                                                            AllArabic,
                                                            AllEnglish) +
                                                        " :",
                                                  ),
                                                  SizedBox(width: 5),
                                                  Icon(
                                                    Icons.local_offer,
                                                    color: Color(0xFF005187),
                                                  ), // Icon for 'Public Telephone'
                                                ]),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: size * 0.3,
                                            child: Row(children: [
                                              Icon(
                                                Icons.local_offer,
                                                color: Color(0xFF005187),
                                              ), // Icon for 'Public Telephone'
                                              SizedBox(width: 5),
                                              Text(
                                                translate('Spécialité',
                                                        AllArabic, AllEnglish) +
                                                    "",
                                              )
                                            ]),
                                          ),
                                          Expanded(
                                            child: Container(
                                              height: 60,
                                              child: DropdownButtonFormField<
                                                  Category>(
                                                decoration: InputDecoration(
                                                  labelText: translate(
                                                      'Spécialité',
                                                      AllArabic,
                                                      AllEnglish),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                ),
                                                value: Categorie,
                                                items: allCategories.map<
                                                    DropdownMenuItem<Category>>(
                                                  (Category value) {
                                                    return DropdownMenuItem<
                                                        Category>(
                                                      value: value,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal:
                                                                    8.0),
                                                        child: Text(
                                                          selectedLanguage ==
                                                                  "English"
                                                              ? value.labelEN
                                                              : selectedLanguage ==
                                                                      "Arabic"
                                                                  ? value
                                                                      .labelAR
                                                                  : value.label,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ).toList(),
                                                onChanged: (Category? value) {
                                                  List_metier = [];
                                                  fetchmetier(value!.id);

                                                  setState(() {
                                                    specialiteController.text =
                                                        value.id.toString();
                                                  });
                                                },
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                SizedBox(
                                  height: 8,
                                ),
                                selectedLanguage == "Arabic"
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Container(
                                              height: 60,
                                              child: DropdownButtonFormField<
                                                  Category>(
                                                decoration: InputDecoration(
                                                  labelText: translate('Metier',
                                                      AllArabic, AllEnglish),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                ),
                                                value: Metier,
                                                items: List_metier.map<
                                                    DropdownMenuItem<Category>>(
                                                  (Category value) {
                                                    return DropdownMenuItem<
                                                        Category>(
                                                      value: value,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal:
                                                                    8.0),
                                                        child: Text(
                                                            selectedLanguage ==
                                                                    "English"
                                                                ? value.labelEN
                                                                : selectedLanguage ==
                                                                        "Arabic"
                                                                    ? value
                                                                        .labelAR
                                                                    : value
                                                                        .label),
                                                      ),
                                                    );
                                                  },
                                                ).toList(),
                                                onChanged: (Category? value) {
                                                  setState(() {
                                                    MetierController.text =
                                                        value!.id.toString();
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                          Container(
                                            width: size * 0.3,
                                            child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    translate(
                                                            'Metier',
                                                            AllArabic,
                                                            AllEnglish) +
                                                        " :",
                                                  ),
                                                  SizedBox(width: 5),
                                                  Icon(
                                                    Icons.work_outline,
                                                    color: Color(0xFF005187),
                                                  ), // Icon for 'Public Telephone'
                                                ]),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: size * 0.3,
                                            child: Row(children: [
                                              Icon(
                                                Icons.work_outline,
                                                color: Color(0xFF005187),
                                              ), // Icon for 'Public Telephone'
                                              SizedBox(width: 5),
                                              Text(
                                                translate('Metier', AllArabic,
                                                    AllEnglish),
                                              )
                                            ]),
                                          ),
                                          Expanded(
                                            child: Container(
                                              height: 60,
                                              child: DropdownButtonFormField<
                                                  Category>(
                                                decoration: InputDecoration(
                                                  labelText: translate('Metier',
                                                      AllArabic, AllEnglish),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                ),
                                                value: Metier,
                                                items: List_metier.map<
                                                    DropdownMenuItem<Category>>(
                                                  (Category value) {
                                                    return DropdownMenuItem<
                                                        Category>(
                                                      value: value,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal:
                                                                    8.0),
                                                        child: Text(
                                                            selectedLanguage ==
                                                                    "English"
                                                                ? value.labelEN
                                                                : selectedLanguage ==
                                                                        "Arabic"
                                                                    ? value
                                                                        .labelAR
                                                                    : value
                                                                        .label),
                                                      ),
                                                    );
                                                  },
                                                ).toList(),
                                                onChanged: (Category? value) {
                                                  setState(() {
                                                    MetierController.text =
                                                        value!.id.toString();
                                                  });
                                                },
                                              ),
                                            ),
                                          )
                                        ],
                                      ),*/
                                buildEditableInfoRow(
                                  selectedLanguage == "Arabic"
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            AutoSizeText(
                                              translate(
                                                  'Nom', AllArabic, AllEnglish),
                                              maxLines: 2,
                                            ),
                                            SizedBox(width: 5),
                                            Icon(
                                              Icons.person,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Nom'
                                          ],
                                        )
                                      : Row(
                                          children: [
                                            Icon(
                                              Icons.person,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Nom'
                                            SizedBox(width: 5),
                                            AutoSizeText(
                                              translate(
                                                  'Nom', AllArabic, AllEnglish),
                                              maxLines: 2,
                                            ), // Translated label for 'Nom'
                                          ],
                                        ),
                                  nomController.text,
                                  size,
                                  (String V) {
                                    setState(() {
                                      nomController.text = V;
                                    });
                                  },
                                ),
                                buildEditableInfoRow(
                                  selectedLanguage == "Arabic"
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            AutoSizeText(
                                              translate('Prenon', AllArabic,
                                                  AllEnglish),
                                              maxLines: 2,
                                            ),
                                            SizedBox(width: 5),
                                            Icon(
                                              Icons.person,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Nom'
                                          ],
                                        )
                                      : Row(
                                          children: [
                                            Icon(
                                              Icons.person,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Nom'
                                            SizedBox(width: 5),
                                            AutoSizeText(
                                              translate('Prenon', AllArabic,
                                                  AllEnglish),
                                              maxLines: 2,
                                            ), // Translated label for 'Nom'
                                          ],
                                        ),
                                  prenomController.text,
                                  size,
                                  (String V) {
                                    setState(() {
                                      prenomController.text = V;
                                    });
                                  },
                                ),
                                buildEditableInfoRow(
                                  selectedLanguage == "Arabic"
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            AutoSizeText(
                                              translate('Email', AllArabic,
                                                  AllEnglish),
                                              maxLines: 2,
                                            ),
                                            SizedBox(width: 5),
                                            Icon(
                                              Icons.email,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Nom'
                                          ],
                                        )
                                      : Row(
                                          children: [
                                            Icon(
                                              Icons.email,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Email'
                                            SizedBox(width: 5),
                                            Text(translate('Email', AllArabic,
                                                AllEnglish)), // Translated label for 'Email'
                                          ],
                                        ),
                                  emailController.text,
                                  size,
                                  (String V) {
                                    setState(() {
                                      emailController.text = V;
                                    });
                                  },
                                ),
                                buildEditableInfoRow(
                                  selectedLanguage == "Arabic"
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            AutoSizeText(
                                              translate('Telephone', AllArabic,
                                                  AllEnglish),
                                              maxLines: 2,
                                            ),
                                            SizedBox(width: 5),
                                            Icon(
                                              Icons.phone,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Nom'
                                          ],
                                        )
                                      : Row(
                                          children: [
                                            Icon(
                                              Icons.phone,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Telephone'
                                            SizedBox(width: 5),
                                            Text(translate(
                                                'Telephone',
                                                AllArabic,
                                                AllEnglish)), // Translated label for 'Telephone'
                                          ],
                                        ),
                                  telephoneController.text,
                                  size,
                                  (String V) {
                                    setState(() {
                                      telephoneController.text = V;
                                    });
                                  },
                                ),
                                buildEditableInfoRow(
                                  selectedLanguage == "Arabic"
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            AutoSizeText(
                                              translate('Disponibilité',
                                                  AllArabic, AllEnglish),
                                              maxLines: 2,
                                            ),
                                            SizedBox(width: 5),
                                            Icon(
                                              Icons.access_time,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Nom'
                                          ],
                                        )
                                      : Row(
                                          children: [
                                            Icon(
                                              Icons.access_time,
                                              color: Color(0xFF005187),
                                            ), // Icon for 'Disponibilité'
                                            SizedBox(width: 5),
                                            Text(translate(
                                                'Disponibilité',
                                                AllArabic,
                                                AllEnglish)), // Translated label for 'Disponibilité'
                                          ],
                                        ),
                                  disponibiliteController.text,
                                  size,
                                  (String V) {
                                    setState(() {
                                      disponibiliteController.text = V;
                                    });
                                  },
                                ),
                                SizedBox(
                                  height: 16,
                                ),
                                Row(
                                  mainAxisAlignment:
                                      selectedLanguage == "Arabic"
                                          ? MainAxisAlignment.center
                                          : MainAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      color: Color(0xFF005187),
                                    ), // Icon for 'Disponibilité'
                                    SizedBox(width: 5),
                                    Text(translate('Adresse', AllArabic,
                                        AllEnglish)), // Translated label for 'Disponibilité'
                                  ],
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                GooglePlaceAutoCompleteTextField(
                                  textEditingController: adresseController,
                                  googleAPIKey:
                                      "AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc",
                                  inputDecoration: InputDecoration(),
                                  debounceTime: 800,
                                  countries: ["ma"],
                                  isLatLngRequired: true,
                                  getPlaceDetailWithLatLng:
                                      (Prediction prediction) {
                                    print("placeDetails" +
                                        prediction.lng.toString());
                                  },
                                  /* itmClick: (Prediction prediction) {
         controller.text=prediction.description;
          controller.selection = TextSelection.fromPosition(TextPosition(offset: prediction.description.length));
        },*/
                                  itemClick: (Prediction prediction) {
                                    adresseController.text =
                                        prediction.description ?? '';
                                    adresseController.selection =
                                        TextSelection.fromPosition(TextPosition(
                                            offset: prediction
                                                .description!.length));
                                  },
                                  itemBuilder:
                                      (context, index, Prediction prediction) {
                                    return Container(
                                      padding: EdgeInsets.all(10),
                                      child: Row(
                                        children: [
                                          Icon(Icons.location_on),
                                          SizedBox(
                                            width: 7,
                                          ),
                                          Expanded(
                                              child: Text(
                                                  "${prediction.description ?? ""}"))
                                        ],
                                      ),
                                    );
                                  },
                                  // if you want to add seperator between list items
                                  seperatedBuilder: Divider(),
                                  // want to show close icon
                                  isCrossBtnShown: true,
                                  // optional container padding
                                  containerHorizontalPadding: 10,
                                ),
                                /*  TextFormField(
                                  controller: adresseController,
                                  maxLines: 3,
                                  minLines: 1,

                                  decoration: InputDecoration(
                                    hintText: translate(
                                        "Adresse", AllArabic, AllEnglish),
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  // Handle onChanged and save the updated value as needed
                                ),*/
                                SizedBox(
                                  height: 8,
                                ),
                                Container(
                                    height: 200,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          15), // Adjust the radius as needed
                                      boxShadow: [
                                        BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 5.0)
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
                                            markerId:
                                                MarkerId('current_position'),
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
                                Row(
                                  children: [
                                    Checkbox(
                                      activeColor: Color(0xFF005187),
                                      value: rememberMe,
                                      onChanged: (value) {
                                        setState(() {
                                          rememberMe = value!;
                                        });
                                      },
                                    ),
                                    Text(
                                      translate('Conditure instantanée',
                                          AllArabic, AllEnglish),
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 20,
                                ),
                                Center(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      updatePrestataireprive();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      primary: Color(0xFF005187),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                      elevation: 3.0,
                                    ),
                                    child: Text(
                                      translate(
                                          'Enregistrer', AllArabic, AllEnglish),
                                      style: TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    ])))),
                    SingleChildScrollView(
                      child: Center(
                        child: Container(
                          //  padding: EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              buildEditableInfoRow(
                                selectedLanguage == "Arabic"
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(translate('Description',
                                              AllArabic, AllEnglish)),
                                          SizedBox(width: 5),
                                          Icon(
                                            Icons.description,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Nom'
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Icon(
                                            Icons.description,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Description'
                                          SizedBox(width: 5),
                                          Text(translate(
                                              'Description',
                                              AllArabic,
                                              AllEnglish)), // Translated label for 'Description'
                                        ],
                                      ),
                                descriptionController.text,
                                size,
                                (String V) {
                                  setState(() {
                                    descriptionController.text = V;
                                  });
                                },
                              ),
                              /*  buildEditableInfoRow(
                                selectedLanguage == "Arabic"
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(translate('Code postal',
                                              AllArabic, AllEnglish)),
                                          SizedBox(width: 5),
                                          Icon(
                                            Icons.location_on,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Nom'
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Zip'
                                          SizedBox(width: 5),
                                          Text(translate(
                                              'Code postal',
                                              AllArabic,
                                              AllEnglish)), // Translated label for 'Zip'
                                        ],
                                      ),
                                zipController.text,
                                size,
                                (String V) {
                                  setState(() {
                                    zipController.text = V;
                                  });
                                },
                              ),*/
                              selectedLanguage == "Arabic"
                                  ? Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                              child: Container(
                                            height: 60,
                                            child:
                                                DropdownButtonFormField<City>(
                                              decoration: InputDecoration(
                                                labelText: translate('Ville',
                                                    AllArabic, AllEnglish),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              value: selectedcity,
                                              items: moroccanCities
                                                  .map<DropdownMenuItem<City>>(
                                                      (City value) {
                                                return DropdownMenuItem<City>(
                                                  value: value,
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8.0),
                                                    child: Text(
                                                        selectedLanguage ==
                                                                "English"
                                                            ? value.nameEN
                                                            : selectedLanguage ==
                                                                    "Arabic"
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
                                          )),
                                          Container(
                                            width: size * 0.3,
                                            padding: EdgeInsets.only(top: 20),
                                            child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    translate('Ville',
                                                        AllArabic, AllEnglish),
                                                  ),
                                                  SizedBox(width: 5),

                                                  Icon(
                                                    Icons.location_city,
                                                    color: Color(0xFF005187),
                                                  ), // Icon for 'Public Telephone'
                                                ]),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: size * 0.3,
                                            padding: EdgeInsets.only(top: 20),
                                            child: Row(children: [
                                              Icon(
                                                Icons.location_city,
                                                color: Color(0xFF005187),
                                              ), // Icon for 'Public Telephone'
                                              SizedBox(width: 5),
                                              Text(
                                                translate('Ville', AllArabic,
                                                    AllEnglish),
                                              )
                                            ]),
                                          ),
                                          Expanded(
                                              child: Container(
                                            height: 60,
                                            child:
                                                DropdownButtonFormField<City>(
                                              decoration: InputDecoration(
                                                labelText: translate('Ville',
                                                    AllArabic, AllEnglish),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              value: selectedcity,
                                              items: moroccanCities
                                                  .map<DropdownMenuItem<City>>(
                                                      (City value) {
                                                return DropdownMenuItem<City>(
                                                  value: value,
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8.0),
                                                    child: Text(
                                                        selectedLanguage ==
                                                                "English"
                                                            ? value.nameEN
                                                            : selectedLanguage ==
                                                                    "Arabic"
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
                                          )),
                                        ],
                                      ),
                                    ),
                              /*     buildEditableInfoRow(
                                selectedLanguage == "Arabic"
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(translate('Téléphone Public',
                                              AllArabic, AllEnglish)),
                                          SizedBox(width: 5),
                                          Icon(
                                            Icons.phone,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Nom'
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Icon(
                                            Icons.phone,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Public Telephone'
                                          SizedBox(width: 5),
                                          Container(
                                              width: size * 0.20,
                                              child: AutoSizeText(
                                                translate('Téléphone Public',
                                                    AllArabic, AllEnglish),
                                                maxLines: 2,
                                              )), // Translated label for 'Public Telephone'
                                        ],
                                      ),
                                publicTelephoneController.text,
                                size,
                                (String V) {
                                  setState(() {
                                    publicTelephoneController.text = V;
                                  });
                                },
                              ),
                              buildEditableInfoRow(
                                selectedLanguage == "Arabic"
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(translate('Courriel public',
                                              AllArabic, AllEnglish)),
                                          SizedBox(width: 5),
                                          Icon(
                                            Icons.email,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Nom'
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Icon(
                                            Icons.email,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Public Email'
                                          SizedBox(width: 5),
                                          Text(
                                            translate('Courriel public',
                                                AllArabic, AllEnglish),
                                          ), // Translated label for 'Public Email'
                                        ],
                                      ),
                                publicEmailController.text,
                                size,
                                (String V) {
                                  setState(() {
                                    publicEmailController.text = V;
                                  });
                                },
                              ),*/
                              buildEditableInfoRow(
                                selectedLanguage == "Arabic"
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(translate('Prix / heure',
                                              AllArabic, AllEnglish)),
                                          SizedBox(width: 5),
                                          Icon(
                                            Icons.money_off,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Nom'
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Icon(
                                            Icons.money_off,
                                            color: Color(0xFF005187),
                                          ), // Icon for 'Public Email'
                                          SizedBox(width: 5),
                                          Text(
                                            translate('Prix / heure', AllArabic,
                                                AllEnglish),
                                          ), // Translated label for 'Public Email'
                                        ],
                                      ),
                                PriceController.text,
                                size,
                                (String V) {
                                  setState(() {
                                    PriceController.text = V;
                                  });
                                },
                              ),
                              SizedBox(
                                height: 8,
                              ),
                              Container(
                                  height: 50,
                                  margin: EdgeInsets.only(bottom: 10.0),
                                  child: Row(
                                    children: [
                                      Container(
                                          height: 50,
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width -
                                              100,
                                          child: TextFormField(
                                            controller: _textFieldController[0],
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
                                                  borderRadius:
                                                      BorderRadius.only(
                                                    // topRight: Radius.circular(12),
                                                    bottomLeft:
                                                        Radius.circular(12),
                                                    topLeft:
                                                        Radius.circular(12),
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
                                                    topRight:
                                                        Radius.circular(12),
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
                              SizedBox(
                                height: 8,
                              ),
                              Container(
                                  height: 50,
                                  margin: EdgeInsets.only(bottom: 10.0),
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
                                                _textFieldController2[0],
                                            decoration: InputDecoration(
                                              labelText: translate('Avantages',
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
                                                inclus2 = value;
                                              });
                                            },
                                          )),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            nbr_widgets2++;
                                            _textFieldController2
                                                .add(TextEditingController());
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                              color: Color.fromARGB(
                                                  255, 44, 126, 47),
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
                              for (int i = 0; i < nbr_widgets2; i++)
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
                                                  _textFieldController2[i + 1],
                                              decoration: InputDecoration(
                                                labelText: translate(
                                                    'Aventages',
                                                    AllArabic,
                                                    AllEnglish),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.only(
                                                    // topRight: Radius.circular(12),
                                                    bottomLeft:
                                                        Radius.circular(12),
                                                    topLeft:
                                                        Radius.circular(12),
                                                    // bottomRight: Radius.circular(12)
                                                  ),
                                                ),
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  inclus2 = value;
                                                });
                                              },
                                            )),
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              nbr_widgets2--;
                                              _textFieldController2
                                                  .removeAt(i + 1);
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                                color: Colors.red,
                                                borderRadius: BorderRadius.only(
                                                    topRight:
                                                        Radius.circular(12),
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
                              SizedBox(
                                height: 10,
                              ),
                              Row(
                                  mainAxisAlignment:
                                      selectedLanguage == "Arabic"
                                          ? MainAxisAlignment.center
                                          : MainAxisAlignment.start,
                                  children: [
                                    Icon(Icons.camera_alt,
                                        color: Color(0xFF005187)),
                                    SizedBox(
                                      width: 5,
                                    ),
                                    Text(
                                      translate("Changer les photos", AllArabic,
                                          AllEnglish),
                                      style: TextStyle(
                                          fontSize: 16, color: Colors.black),
                                    ),
                                  ]),
                              Container(
                                height: 100,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: 5,
                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                        onTap: () => _getImage(index),
                                        child: Container(
                                            width: 100,
                                            margin: EdgeInsets.all(8.0),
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
                                            child: _images.length >= index &&
                                                    _images[index] != null
                                                ? ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12.0),
                                                    child: Stack(
                                                      children: [
                                                        Image.file(
                                                          _images[index]!,
                                                          fit: BoxFit.cover,
                                                          width:
                                                              double.infinity,
                                                          height:
                                                              double.infinity,
                                                        ),
                                                        Positioned(
                                                            top: 0,
                                                            right: 0,
                                                            child:
                                                                GestureDetector(
                                                              onTap: () {
                                                                print("id : " +
                                                                    images[index]
                                                                        .id);
                                                                setState(() {
                                                                  _images[index] =
                                                                      null;
                                                                  images[index]
                                                                          .url =
                                                                      images[index]
                                                                          .id;
                                                                  images[index]
                                                                          .id =
                                                                      '-3';
                                                                });
                                                              },
                                                              child: Icon(
                                                                Icons.close,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                            ))
                                                      ],
                                                    ),
                                                  )
                                                : (index >= images.length ||
                                                        images[index].url ==
                                                            '' ||
                                                        images[index].id ==
                                                            '-3')
                                                    ? Center(
                                                        child: Icon(
                                                          Icons.image_outlined,
                                                          size: 40,
                                                          color:
                                                              Colors.grey[500],
                                                        ),
                                                      )
                                                    : ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12.0),
                                                        child: Stack(children: [
                                                          Image.network(
                                                            images[index].url,
                                                            fit: BoxFit.cover,
                                                            width:
                                                                double.infinity,
                                                            height:
                                                                double.infinity,
                                                          ),
                                                          Positioned(
                                                              top: 0,
                                                              right: 0,
                                                              child:
                                                                  GestureDetector(
                                                                onTap: () {
                                                                  // Remove the image from the list when the close icon is clicked
                                                                  setState(() {
                                                                    _images[index] =
                                                                        null;
                                                                    images[index]
                                                                            .url =
                                                                        images[index]
                                                                            .id;
                                                                    images[index]
                                                                            .id =
                                                                        '-3';
                                                                  });
                                                                },
                                                                child: Icon(
                                                                  Icons.close,
                                                                  color: Colors
                                                                      .grey,
                                                                ),
                                                              ))
                                                        ]))));
                                  },
                                ),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Center(
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (selectedcity != null) {
                                      callallfunctions();
                                    } else {
                                      ElegantNotification.error(
                                        animationDuration:
                                            const Duration(milliseconds: 600),
                                        width: 360,
                                        notificationPosition:
                                            NotificationPosition.bottomCenter,
                                        animation: AnimationType.fromBottom,
                                        title: const Text('Error'),
                                        description:
                                            Text("vil ne peut pas etre null"),
                                        onDismiss: () {},
                                      ).show(context);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    primary: Color(0xFF005187),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    elevation: 3.0,
                                  ),
                                  child: Text(
                                    translate(
                                        'Enregistrer', AllArabic, AllEnglish),
                                    style: TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ]),
          ),
        ));
  }

  Widget buildEditableInfoRow(
    Widget label,
    String value,
    double size,
    Function(String) onValueChanged,
  ) {
    print("abc " + value);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: selectedLanguage == "Arabic"
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextFormField(
                    // controller: controller,
                    initialValue: value,
                    onChanged: (value) {
                      onValueChanged(value);
                    },
                    decoration: InputDecoration(
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    // Handle onChanged and save the updated value as needed
                  ),
                ),
                Container(
                  width: size * 0.3,
                  padding: EdgeInsets.only(top: 10),
                  child: label,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: size * 0.3,
                  padding: EdgeInsets.only(top: 10),
                  child: label,
                ),
                Expanded(
                  child: TextFormField(
                    // controller: controller,
                    initialValue: value,
                    onChanged: (value) {
                      onValueChanged(value);
                    },
                    decoration: InputDecoration(
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    // Handle onChanged and save the updated value as needed
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title, IconData iconData) {
    return Padding(
      padding: EdgeInsets.only(top: 16, right: 16, left: 16, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            iconData,
            color: Color(0xFF005187),
          ),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF005187),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: must_be_immutable
class InfoTab3 extends StatefulWidget {
  final PrestataireData prestataire;
  Function updatePrestataire;
  InfoTab3({required this.prestataire, required this.updatePrestataire});

  @override
  _InfoTab3State createState() => _InfoTab3State();
}

class _InfoTab3State extends State<InfoTab3> {
  TextEditingController Noms = TextEditingController();
  TextEditingController RIB = TextEditingController();
  TextEditingController banque = TextEditingController();
  TextEditingController Swift = TextEditingController();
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

  @override
  void dispose() {
    // Dispose of the TextEditingControllers when the widget is disposed
    Noms.dispose();
    RIB.dispose();
    banque.dispose();
    Swift.dispose();
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadLanguage();

    Noms.text = widget.prestataire.compteNom;
    RIB.text = widget.prestataire.compteRib;
    banque.text = widget.prestataire.compteNomBanque;
    Swift.text = widget.prestataire.compteSwift;
  }

  Future<void> updatePrestataire() async {
    String apiUrl = 'https://app.aircub.ma/api/prestataire/update/bank';
    print(apiUrl);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();

    Map<String, dynamic> requestBody = {
      "rib": RIB.text,
      "nom": Noms.text,
      "nom_banque": banque.text,
      "swift": Swift.text
    };
    requestBody.forEach((key, value) {
      print('$key: $value');
    });
    final http.Response response = await http.put(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': '$authToken',
      },
      body: jsonEncode(requestBody),
    );
    print("status code " + response.statusCode.toString());
    print(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Reservation successful');
      ElegantNotification.success(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Success'),
        description: const Text('mise a our sucess'),
        onDismiss: () {},
      ).show(context);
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
    widget.updatePrestataire();
  }

  @override
  Widget build(BuildContext context) {
    double size = MediaQuery.of(context).size.width;
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
              translate("Information bancaire", AllArabic, AllEnglish),
              Icons.account_balance),
          buildEditableInfoRow(
              translate('Nom', AllArabic, AllEnglish), Noms.text, size,
              (String V) {
            setState(() {
              Noms.text = V;
            });
          }),
          buildEditableInfoRow(
              translate('RIB (Numéro de compte)', AllArabic, AllEnglish),
              RIB.text,
              size, (String V) {
            setState(() {
              RIB.text = V;
            });
          }),
          buildEditableInfoRow(
              translate('Nom de la banque', AllArabic, AllEnglish),
              banque.text,
              size, (String V) {
            setState(() {
              banque.text = V;
            });
          }),
          buildEditableInfoRow(
              translate('Swift (optionnel)', AllArabic, AllEnglish),
              Swift.text,
              size, (String V) {
            setState(() {
              Swift.text = V;
            });
          }),
          SizedBox(
            height: 20,
          ),
          Center(
            child: ElevatedButton(
              onPressed: () {
                updatePrestataire();
              },
              style: ElevatedButton.styleFrom(
                primary: Color(0xFF005187),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                elevation: 3.0,
              ),
              child: Text(
                translate('Enregistrer', AllArabic, AllEnglish),
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 10,
          ),
        ],
      ),
    );
  }

  Widget buildEditableInfoRow(String label, String value, double size,
      Function(String) onValueChanged) {
    print("abc " + value);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: size * 0.3,
            padding: EdgeInsets.only(top: 20),
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: TextFormField(
              // controller: controller,
              initialValue: value,
              onChanged: (value) {
                onValueChanged(value);
              },
              decoration: InputDecoration(
                contentPadding:
                    EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              // Handle onChanged and save the updated value as needed
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData iconData) {
    return Padding(
      padding: EdgeInsets.only(top: 16, right: 16, left: 16, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            iconData,
            color: Color(0xFF005187),
          ),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF005187),
            ),
          ),
        ],
      ),
    );
  }
}

class PrestataireData {
  String specialiteId = '';
  String specialiteAR = '';
  String specialiteFR = '';
  String specialiteEN = '';
  String fullName = '';
  String email = '';
  String adresse = '';
  String tel = '';
  String availability = '';
  String createdAt = '';
  String zip = '';
  String villeId = '';
  String villAR = '';
  String villFR = '';
  String villEN = '';
  String title = '';
  String pubTel = '';
  String pubEmail = '';
  String description = '';
  String Metier_id = '';
  String Metier_FR = '';
  String Metier_AR = '';
  String Metier_EN = '';
  bool intent = false;
  String compteNom = '';
  String compteNomBanque = '';
  String compteRib = '';
  String compteSwift = '';
  String price = '';
  List<costumiamge> images = [];
  PrestataireData();
}

class costumiamge {
  String url = '';
  String id = '';
  String originalid = '';

  costumiamge({required this.url, required this.id, required this.originalid});
}
