import 'dart:convert';
import 'dart:io';

import 'package:aircub/screens/home_page.dart';
import 'package:aircub/screens/login_view.dart';
import 'package:aircub/transition/signup_tr.dart';
import 'package:aircub/utils/logger.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:http/http.dart' as http;
import 'package:toggle_switch/toggle_switch.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/Client/categories.dart';
import '../models/Client/city.dart';
import '../transition/drawer_tr.dart';

class PristataireSignUpView extends StatefulWidget {
  final bool comes;
  const PristataireSignUpView({Key? key, required this.comes})
      : super(key: key);

  @override
  State<PristataireSignUpView> createState() => _PristataireSignUpViewState();
}

class _PristataireSignUpViewState extends State<PristataireSignUpView> {
  bool isLoading = false;
  bool screenLoading = true;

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
  bool authStepRequired = true;
  late SharedPreferences _prefs;
  String selectedLanguage = '';
  Future<void> _loadLanguage() async {
    _prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedLanguage = _prefs.getString('selectedLanguage') ?? 'Frensh';
    });
  }

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  final _formKey3 = GlobalKey<FormState>();
  final _formKey4 = GlobalKey<FormState>();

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

  Future<String> encodeFileToBase64(File file) async {
    List<int> fileBytes = await file.readAsBytes();
    String base64Encoded = base64Encode(fileBytes);
    return base64Encoded;
  }

  void showVerificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          backgroundColor: Color(0xFF005187),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_user,
                size: 50,
                color: Colors.white,
              ),
              SizedBox(height: 10),
              Text(
                translate('Votre compte est en cours de vérification',
                    AllArabic, AllEnglish),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                translate(
                    "Vous vous connecterez en tant que client pour l'instant !",
                    AllArabic,
                    AllEnglish),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  if (widget.comes) {
                    Navigator.pop(context);
                  } else {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => MyHomePage()),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, // background color
                ),
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: Color(0xFF005187), // text color
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Category> allCategories = [];
  Category? Categorie;
  Category? Metier;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  dispose() {
    mapController.dispose();
    nameController.dispose();
    prenameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    adresseController.dispose();
    price.dispose();
    ICEPRO.dispose();
    super.dispose();
  }

  _checkIfUserDataExist() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (prefs.getString('authToken')?.isNotEmpty ?? false) {
      if (prefs.containsKey('firstname')) {
        prenameController.text = prefs.getString('firstname') ?? '';
      }

      if (prefs.containsKey('lastname')) {
        nameController.text = prefs.getString('lastname') ?? '';
      }

      if (prefs.containsKey('email')) {
        emailController.text = prefs.getString('email') ?? '';
      }

      if (prefs.containsKey('phone')) {
        phoneController.text = prefs.getString('phone') ?? '';
      }

      if (prefs.containsKey('password')) {
        passwordController.text = prefs.getString('password') ?? '';
        confirmPasswordController.text = prefs.getString('password') ?? '';
        if (passwordController.text.length > 5) {
          setState(() {
            authStepRequired = false;
            totalSteps = 2;
          });
        }
      }
    }
  }

  loadData() async {
    try {
      _loadLanguage();
      getCurrentLocation();
      getCities();
      getCategories();
      if (Categorie != null) {
        fetchmetier(Categorie!.id);
      }
      await _checkIfUserDataExist();
    } catch (e) {
      DevLogger.log(e);
    }
    setState(() {
      screenLoading = false;
    });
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

  int activeStep = 0;
  int totalSteps = 3;

  @override
  void reassemble() {
    super.reassemble();
    setState(() {
      isLoading = false;
    });
  }

  String formattedAddress = '';
  String postalCode = '';
  String country = '';
  String latitudes = '';
  String longitudes = '';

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
              // if (allCategories.isNotEmpty) {
              //   Categorie = allCategories.first;
              // }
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

//here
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
  bool metiersLoading = false;
  bool loading = true;

  Future<void> fetchmetier(int met) async {
    try {
      setState(() {
        metiersLoading = true;
      });
      final response = await http.get(
          Uri.parse('https://app.aircub.ma/api/metiers-by-category/${met}'));
      DevLogger.log("BODY METIER: ${response.body.toString()}");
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
          if (List_metier.isNotEmpty) Metier = List_metier.first;
          loading = false;
        });
      } else {
        throw Exception('Failed to load services');
      }
    } catch (e) {
      DevLogger.log(e);
    }
    setState(() {
      loading = false;
      metiersLoading = false;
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

  Future<void> getAddressFromCoordinates(
      double latitude, double longitude) async {
    try {
      final apiKey = 'AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc';
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$apiKey';
      final response = await http.get(Uri.parse(url));
      final decodedResponse = json.decode(response.body);
      print(url);
      print(decodedResponse);

      if (decodedResponse['status'] == 'OK') {
        final results = decodedResponse['results'] as List<dynamic>;
        if (results.isNotEmpty) {
          final addressComponentsw =
              results.first['formatted_address'] as String;

          setState(() {
            adresseController.text = addressComponentsw;
          });

          final addressComponents =
              results.first['address_components'] as List<dynamic>;
          final geometry = results.first['geometry'] as Map<String, dynamic>;
          final location = geometry['location'] as Map<String, dynamic>;
          formattedAddress = results.first['formatted_address'] as String;
          postalCode =
              _extractAddressComponent(addressComponents, 'postal_code');
          country = _extractAddressComponent(addressComponents, 'country');
          latitudes = location['lat'].toString();
          longitudes = location['lng'].toString();

          print('Formatted Address: $formattedAddress');
          print('Postal Code: $postalCode');
          print('Country: $country');
          print('Latitude: $latitude');
          print('Longitude: $longitude');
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

  String _extractAddressComponent(
      List<dynamic> addressComponents, String type) {
    for (var component in addressComponents) {
      final types = component['types'] as List<dynamic>;
      if (types.contains(type)) {
        return component['long_name'] as String;
      }
    }
    return '';
  }

  void _onMapTap(LatLng location) {
    setState(() {
      currentPosition = location;
    });
    getAddressFromCoordinates(location.latitude, location.longitude);
  }

  Future<void> savePrestataire() async {
    print("im executed");
    DevLogger.log('Gerjhdfjhdsjfhjkdshfkdjshfsdkhfdshfskj');
    if (nameController.text.length > 2 &&
        prenameController.text.length > 2 &&
        phoneController.text.length > 8 &&
        passwordController.text.length > 4 &&
        formattedAddress.length > 1 &&
        Profilepicture != null &&
        ((!protrue && (CINback != null && CINfront != null) || protrue)) &&
        (protrue && ICEPRO.text != '' || !protrue)) {
      String? preName = prenameController.text;
      String? newName = nameController.text;
      String? email = emailController.text;
      String? newPhone = phoneController.text;
      String? newPassword = passwordController.text;

      if (selectedcity == null) {
        AudioPlayer player = AudioPlayer();
        await player.setAsset("assets/error-call-to-attention-129258.mp3");
        player.play();
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: const Text('City is missing.'),
          onDismiss: () {},
        ).show(context);
        setState(() {
          isLoading = false;
        });
        return;
      }

      if (Categorie == null) {
        AudioPlayer player = AudioPlayer();
        await player.setAsset("assets/error-call-to-attention-129258.mp3");
        player.play();
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: const Text('Category is missing.'),
          onDismiss: () {},
        ).show(context);
        setState(() {
          isLoading = false;
        });
        return;
      }

      if (Metier == null) {
        AudioPlayer player = AudioPlayer();
        await player.setAsset("assets/error-call-to-attention-129258.mp3");
        player.play();
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: const Text('Job is missing.'),
          onDismiss: () {},
        ).show(context);
        setState(() {
          isLoading = false;
        });
        return;
      }

      if (authStepRequired) {
        DevLogger.log('Creating a new service provider...');
        String url = 'https://app.aircub.ma/api/register-seller';

        String image = "";
        String cin_verso = "";
        String cin_recto = "";
        String carte_gris = "";
        String permis = "";

        if (Profilepicture != null) {
          image = await encodeFileToBase64(Profilepicture!);
        }

        if (CINback != null) {
          cin_verso = await encodeFileToBase64(CINback!);
        }

        if (CINfront != null) {
          cin_recto = await encodeFileToBase64(CINfront!);
        }

        if (cartegris != null) {
          carte_gris = await encodeFileToBase64(cartegris!);
        }

        if (permi != null) {
          permis = await encodeFileToBase64(permi!);
        }

        Map<String, String> body = {
          "firstname": preName,
          "lastname": newName,
          "tel": newPhone,
          "email": email,
          "password": newPassword,
          "city": selectedcity!.id.toString(),
          "specialite": Categorie!.id.toString(),
          "metier": Metier!.id.toString(),
          "image": image,
          "cin_verso": cin_verso,
          "cin_recto": cin_recto,
          "carte_gris": carte_gris,
          "permis": permis,
          "price": price.text,
          "pro": protrue ? '1' : '0',
          "instant": instantane ? '1' : '0',
          "ice": ICEPRO.text,
          "location": formattedAddress,
          "adresse": formattedAddress.split(",")[0],
          "lat": latitudes,
          "lon": longitudes,
          "country": country,
          "postal_code": postalCode,
          'lang': 'fr',
        };

        body.forEach((key, value) {
          print('$key: $value');
        });

        try {
          final response = await http.post(
            Uri.parse(url),
            body: body,
          );

          DevLogger.log(response.body);

          if (response.statusCode == 201 || response.statusCode == 200) {
            final rawData = jsonDecode(response.body);
            String tokenFromResponse = rawData['token'];
            final data = rawData['prestataire'];

            SharedPreferences prefs = await SharedPreferences.getInstance();
            prefs.setString('time', DateTime.now().toString().substring(0, 10));

            print('Before saving to SharedPreferences:');
            print('authToken: $tokenFromResponse');
            print('name: $newName');
            print('email: $email');
            print('phone: $newPhone');
            print('id: ${data['id']}');
            print('password: $newPassword');

            prefs.setString('authToken', tokenFromResponse);
            prefs.setString('firstname', preName);
            prefs.setString('lastname', newName);
            prefs.setString('email', email);
            prefs.setString('phone', newPhone);
            prefs.setString('id', data['id'].toString());
            prefs.setString('password', newPassword);
            prefs.setString('roles', 'User_Prestataire');
            print("API call successful");

            nameController.clear();
            phoneController.clear();
            emailController.clear();
            passwordController.clear();
            confirmPasswordController.clear();
            _formKey1.currentState?.reset();
            _formKey2.currentState?.reset();
            _formKey3.currentState?.reset();
            _formKey4.currentState?.reset();

            showVerificationDialog(context);
          } else {
            var responseBody = json.decode(response.body);

            print('error');
            if (responseBody.containsKey('errors')) {
              var errorField = responseBody['errors'];

              // Check if the error field is a Map and not empty
              if (errorField is Map && errorField.isNotEmpty) {
                // Get the first key
                var firstKey = errorField.keys.first;

                // Get the first value of the first key
                var firstValue = errorField[firstKey];

                if (firstValue is List) {
                  firstValue = firstValue.join('\n');
                }
                // Show the error notification
                ElegantNotification.error(
                  animationDuration: const Duration(milliseconds: 600),
                  width: 360,
                  notificationPosition: NotificationPosition.bottomCenter,
                  animation: AnimationType.fromBottom,
                  title: const Text('Error'),
                  description: Text('$firstValue'),
                  onDismiss: () {},
                ).show(context);

                // Print the error message for debugging
                print(
                    "API call failed with status code ${response.statusCode}: $firstValue");
              }
            }
          }
        } catch (e) {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            notificationPosition: NotificationPosition.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text("Error during API call: $e"),
            onDismiss: () {},
          ).show(context);
          print("Error during API call: $e");
        }
      } else {
        DevLogger.log(
            'setting profile for new service provider after passing from client view...');
        String url = 'https://app.aircub.ma/api/validate-profile';

        String image = "";
        String cin_verso = "";
        String cin_recto = "";
        String carte_gris = "";
        String permis = "";

        if (Profilepicture != null) {
          image = await encodeFileToBase64(Profilepicture!);
        }

        if (CINback != null) {
          cin_verso = await encodeFileToBase64(CINback!);
        }

        if (CINfront != null) {
          cin_recto = await encodeFileToBase64(CINfront!);
        }

        if (cartegris != null) {
          carte_gris = await encodeFileToBase64(cartegris!);
        }

        if (permi != null) {
          permis = await encodeFileToBase64(permi!);
        }

        Map<String, String> body = {
          "firstname": preName,
          "lastname": newName,
          "tel": newPhone,
          "city": selectedcity!.id.toString(),
          "specialite": Categorie!.id.toString(),
          "metier": Metier!.id.toString(),
          "image": image,
          "cin_verso": cin_verso,
          "cin_recto": cin_recto,
          "carte_gris": carte_gris,
          "permis": permis,
          "price": price.text,
          "pro": protrue ? '1' : '0',
          "instant": instantane ? '1' : '0',
          "ice": ICEPRO.text,
          "location": formattedAddress,
          "adresse": formattedAddress.split(",")[0],
          "lat": latitudes,
          "lon": longitudes,
          "country": country,
          "postal_code": postalCode,
          'lang': 'fr',
        };

        body.forEach((key, value) {
          print('$key: $value');
        });

        try {
          final response = await http.put(Uri.parse(url), body: body, headers: {
            'Authorization': "Bearer ${_prefs.getString('authToken')}",
            // 'Content-Type': 'application/json',
          });

          DevLogger.log(response.body);

          if (response.statusCode == 201 || response.statusCode == 200) {
            final rawData = jsonDecode(response.body);

            DevLogger.log(rawData);

            final data = rawData['prestataire'];

            SharedPreferences prefs = await SharedPreferences.getInstance();
            // prefs.setString('time', DateTime.now().toString().substring(0, 10));

            print('Before saving to SharedPreferences:');
            // print('authToken: $tokenFromResponse');
            print('name: $newName');
            print('email: $email');
            print('phone: $newPhone');
            print('id: ${data['id']}');
            print('password: $newPassword');

            // prefs.setString('authToken', tokenFromResponse);
            // prefs.setString('firstname', preName);
            // prefs.setString('lastname', newName);
            // prefs.setString('email', email);
            // prefs.setString('phone', newPhone);
            // prefs.setString('id', data['id'].toString());
            // prefs.setString('password', newPassword);
            // prefs.setString('roles', 'User_Prestataire');
            prefs.setBool('prestataire_verified', data['prestataire_verified']);
            DevLogger.log("API call successful");

            nameController.clear();
            phoneController.clear();
            emailController.clear();
            passwordController.clear();
            confirmPasswordController.clear();
            _formKey1.currentState?.reset();
            _formKey2.currentState?.reset();
            _formKey3.currentState?.reset();
            _formKey4.currentState?.reset();

            Navigator.pop(context, true);
          } else {
            var responseBody = json.decode(response.body);

            print('error');
            if (responseBody.containsKey('errors')) {
              var errorField = responseBody['errors'];

              // Check if the error field is a Map and not empty
              if (errorField is Map && errorField.isNotEmpty) {
                // Get the first key
                var firstKey = errorField.keys.first;

                // Get the first value of the first key
                var firstValue = errorField[firstKey];

                if (firstValue is List) {
                  firstValue = firstValue.join('\n');
                }
                // Show the error notification
                ElegantNotification.error(
                  animationDuration: const Duration(milliseconds: 600),
                  width: 360,
                  notificationPosition: NotificationPosition.bottomCenter,
                  animation: AnimationType.fromBottom,
                  title: const Text('Error'),
                  description: Text('$firstValue'),
                  onDismiss: () {},
                ).show(context);

                Navigator.pop(context, false);
                // Print the error message for debugging
                print(
                    "API call failed with status code ${response.statusCode}: $firstValue");
              }
            }
          }
        } catch (e) {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            notificationPosition: NotificationPosition.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: Text(translate(
                "Une erreur inattendue s'est produite, réessayez plus tard",
                AllArabic,
                AllEnglish)),
            onDismiss: () {},
          ).show(context);
          DevLogger.log("Error during API call: $e");
          Navigator.pop(context, false);
        }
      }
    } else {
      String errorMessage = '';

      if (nameController.text.length <= 2) {
        errorMessage = 'Nom';
      } else if (prenameController.text.length <= 2) {
        errorMessage = 'Prénom';
      } else if (phoneController.text.length <= 8) {
        errorMessage = 'Numéro de téléphone';
      } else if (passwordController.text.length <= 3) {
        errorMessage = 'Mot de passe';
      } else if (Profilepicture == null) {
        errorMessage = 'Photo de profil';
      } else if (!protrue && (CINback == null || CINfront == null)) {
        errorMessage = 'Images CIN';
      } else if (protrue && ICEPRO.text == '') {
        errorMessage = 'Numéro ICE';
      } else if (formattedAddress == '') {
        errorMessage = 'Adresse';
      }
      if (errorMessage.isNotEmpty) {
        AudioPlayer player = AudioPlayer();
        await player.setAsset("assets/error-call-to-attention-129258.mp3");
        player.play();
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text('Veuillez fournir le $errorMessage.'),
          onDismiss: () {},
        ).show(context);
        setState(() {
          isLoading = false;
        });
        return;
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isLastStep = activeStep == totalSteps;
    if (screenLoading) {
      return Center(
        child: JumpingDots(
          color: Color(0xFF005187),
          radius: 10,
          numberOfDots: 3,
          animationDuration: Duration(milliseconds: 200),
        ),
      );
    }
    return Stepper(
      key: UniqueKey(),
      margin: EdgeInsets.zero,
      elevation: 1,
      type: StepperType.horizontal,
      currentStep: activeStep,
      onStepContinue: () {
        setState(() {
          if (activeStep < totalSteps) {
            activeStep++;
          }
        });
      },
      onStepCancel: () {
        setState(() {
          if (activeStep > 0) {
            activeStep--;
          }
        });
      },
      controlsBuilder: (BuildContext context, ControlsDetails details) {
        return Container(
          padding:
              EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.04),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              if (activeStep > 0)
                ElevatedButton(
                  onPressed: isLoading ? null : details.onStepCancel,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    elevation: 3, // Set elevationh
                    backgroundColor: const Color(0xFF005187),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back,
                          color: Color.fromARGB(255, 255, 255, 255),
                          size: 24,
                        ),
                        SizedBox(width: 8),
                        Text(
                          translate('Retour', AllArabic, AllEnglish),
                          style: TextStyle(
                              fontSize: 16,
                              color: Color.fromARGB(255, 255, 255, 255)),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(width: 20),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (activeStep == 0) {
                          if (_formKey1.currentState!.validate() &&
                              Profilepicture != null) {
                            details.onStepContinue!();
                            return;
                          }
                        } else if (activeStep == 1) {
                          // if (addressController.text != '' && _selectedCity != null) {
                          if (_formKey2.currentState!.validate() &&
                              Categorie != null &&
                              Metier != null) {
                            details.onStepContinue!();
                            return;
                          }
                          // }
                        } else if (activeStep == 2) {
                          if (adresseController.text.trim().isNotEmpty &&
                              selectedcity != null) {
                            if (isLastStep) {
                              DevLogger.log("Galloo");
                              setState(() {
                                isLoading = true;
                              });
                              await savePrestataire();
                              return;
                            } else {
                              details.onStepContinue!();
                            }
                            return;
                          }
                        } else if (isLastStep) {
                          if (_formKey4.currentState!.validate()) {
                            setState(() {
                              isLoading = true;
                            });
                            await savePrestataire();
                            return;
                          }
                        } else {
                          AudioPlayer player = AudioPlayer();
                          await player.setAsset(
                              "assets/error-notification-banjo-45430.wav");
                          player.play();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  elevation: 3, // Set elevationh
                  backgroundColor:
                      Color(0xFF005187), // Set button background color
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(10.0), // Set border radius
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isLastStep
                            ? translate(
                                'S\'inscrire', signup_arabic, signup_english)
                            : translate('Suivant', AllArabic, AllEnglish),
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        isLastStep ? Icons.check : Icons.arrow_forward,
                        color: Colors.white,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
        // return activeStep != widget.steps
        //     ? Row(
        //         mainAxisAlignment: MainAxisAlignment.center,
        //         children: <Widget>[
        //           ElevatedButton(
        //             onPressed: details.onStepCancel,
        //             style: ElevatedButton.styleFrom(
        //               padding: EdgeInsets.symmetric(horizontal: 8),
        //               elevation: 3, // Set elevationh
        //               backgroundColor: Color(0xFF005187), // Set button background color
        //               shape: RoundedRectangleBorder(
        //                 borderRadius: BorderRadius.circular(10.0), // Set border radius
        //               ),
        //             ),
        //             child: Padding(
        //               padding: const EdgeInsets.all(8.0),
        //               child: Row(
        //                 mainAxisSize: MainAxisSize.min,
        //                 children: [
        //                   Icon(
        //                     Icons.arrow_back,
        //                     color: Color.fromARGB(255, 255, 255, 255),
        //                     size: 24,
        //                   ),
        //                   SizedBox(width: 8),
        //                   Text(
        //                     translate('Retour', AllArabic, AllEnglish),
        //                     style: TextStyle(fontSize: 16, color: Color.fromARGB(255, 255, 255, 255)),
        //                   ),
        //                 ],
        //               ),
        //             ),
        //           ),
        //           const SizedBox(width: 20),
        //           ElevatedButton(
        //             onPressed: () {
        //               if (activeStep == 0) {
        //                 details.onStepContinue!();
        //               }
        //               if (activeStep == 1) {
        //                 if (addressController.text != '' && _selectedCity != null) {
        //                   details.onStepContinue!();
        //                 }
        //               }
        //               if (activeStep == 2) {
        //                 if (objectController.text != '') {
        //                   details.onStepContinue!();
        //                 }
        //               }
        //               if (activeStep == 3 && widget.steps == 4) {
        //                 details.onStepContinue!();
        //               }
        //             },
        //             style: ElevatedButton.styleFrom(
        //               padding: EdgeInsets.symmetric(horizontal: 8),
        //               elevation: 3, // Set elevationh
        //               backgroundColor: Color(0xFF005187), // Set button background color
        //               shape: RoundedRectangleBorder(
        //                 borderRadius: BorderRadius.circular(10.0), // Set border radius
        //               ),
        //             ),
        //             child: Padding(
        //               padding: const EdgeInsets.all(8.0),
        //               child: Row(
        //                 mainAxisSize: MainAxisSize.min,
        //                 children: [
        //                   Text(
        //                     translate('Suivant', AllArabic, AllEnglish),
        //                     style: TextStyle(fontSize: 16, color: Colors.white),
        //                   ),
        //                   SizedBox(width: 8),
        //                   Icon(
        //                     Icons.arrow_forward,
        //                     color: Colors.white,
        //                     size: 24,
        //                   ),
        //                 ],
        //               ),
        //             ),
        //           ),
        //         ],
        //       )
        //     :

        // Row(
        //   mainAxisAlignment: MainAxisAlignment.end,
        //   children: <Widget>[
        //     isLoading
        //         ? const Center(child: CircularProgressIndicator())
        //         : TextButton(
        //             onPressed: () {},
        //             style: ElevatedButton.styleFrom(
        //               padding:const EdgeInsets.symmetric(horizontal: 8),
        //               elevation: 3, // Set elevationh
        //               backgroundColor: const Color(0xFF005187),
        //               shape: RoundedRectangleBorder(
        //                 borderRadius: BorderRadius.circular(10.0),
        //               ),
        //             ),
        //             child: Padding(
        //               padding: const EdgeInsets.all(8.0),
        //               child: Row(
        //                 mainAxisSize: MainAxisSize.min,
        //                 children: [
        //                   Text(
        //                     translate('Comfirmer', AllArabic, AllEnglish),
        //                     style: TextStyle(fontSize: 16, color: Colors.white),
        //                   ),
        //                   SizedBox(width: 8),
        //                   Icon(
        //                     Icons.check,
        //                     color: Colors.white,
        //                     size: 24,
        //                   ),
        //                 ],
        //               ),
        //             ),
        //           ),
        //     const SizedBox(width: 20),
        //     TextButton(
        //       onPressed: details.onStepCancel,
        //       style: TextButton.styleFrom(
        //         backgroundColor: Color(0xFF005187), // Set text color
        //         shape: RoundedRectangleBorder(
        //           borderRadius: BorderRadius.circular(10.0), // Set border radius
        //         ),
        //       ),
        //       child: Padding(
        //         padding: const EdgeInsets.symmetric(vertical: 2.0),
        //         child: Row(
        //           mainAxisSize: MainAxisSize.min,
        //           children: [
        //             Icon(
        //               Icons.arrow_back,
        //               color: Color.fromARGB(255, 255, 255, 255),
        //               size: 24,
        //             ),
        //             SizedBox(width: 8),
        //             Text(
        //               translate('Retour', AllArabic, AllEnglish),
        //               style: TextStyle(fontSize: 16, color: Color.fromARGB(255, 255, 255, 255)),
        //             ),
        //           ],
        //         ),
        //       ),
        //     ),
        //     /* TextButton(
        //         onPressed: details.onStepCancel,
        //         child: const Text('CANCEL'),
        //       ),*/
        //   ],
        // );
      },
      physics: const ClampingScrollPhysics(),
      onStepTapped: (step) {
        // setState(() {
        //   activeStep = step;
        // });
      },
      steps: [
        Step(
          isActive: activeStep >= 0,
          title: const SizedBox.shrink(),
          content: _buildPersonalInfoStep(),
        ),
        Step(
          isActive: activeStep >= 1,
          title: Container(),
          content: _buildCompanyInfoStep(),
        ),
        Step(
          isActive: activeStep >= 2,
          title: Container(),
          content: _buildAddressInfoStep(),
        ),
        if (authStepRequired)
          Step(
            isActive: activeStep >= 3,
            title: Container(),
            content: _buildAuthInfoStep(),
          ),
      ],
    );
    // Padding(
    //       padding: const EdgeInsets.symmetric(horizontal: 20),
    //       child: Form(
    //         key: _formKey,
    //         child: Column(
    //           mainAxisAlignment: MainAxisAlignment.start,
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             TextFormField(
    //               style: const TextStyle(fontSize: 16),
    //               decoration: InputDecoration(
    //                 prefixIcon: Icon(Icons.account_circle),
    //                 hintText: translate('Prénom', signup_arabic, signup_english),
    //                 contentPadding: EdgeInsets.all(16),
    //                 border: OutlineInputBorder(
    //                   borderRadius: BorderRadius.all(Radius.circular(15)),
    //                 ),
    //               ),
    //               controller: prenameController,
    //               validator: (value) {
    //                 if (value == null || value.isEmpty || value.length < 2) {
    //                   return 'Veuillez entrer votre nom complet';
    //                 }
    //                 return null;
    //               },
    //             ),
    //             SizedBox(
    //               height: size.height * 0.02,
    //             ),
    //             TextFormField(
    //               style: const TextStyle(fontSize: 16),
    //               decoration: InputDecoration(
    //                 prefixIcon: Icon(Icons.person),
    //                 hintText: translate('Nom', signup_arabic, signup_english),
    //                 contentPadding: EdgeInsets.all(16),
    //                 border: OutlineInputBorder(
    //                   borderRadius: BorderRadius.all(Radius.circular(15)),
    //                 ),
    //               ),
    //               controller: nameController,
    //               validator: (value) {
    //                 if (value == null || value.isEmpty || value.length < 2) {
    //                   return 'Veuillez entrer votre nom complet';
    //                 }
    //                 return null;
    //               },
    //             ),
    //             SizedBox(
    //               height: size.height * 0.02,
    //             ),
    //             TextFormField(
    //               style: const TextStyle(fontSize: 16),
    //               decoration: InputDecoration(
    //                 prefixIcon: Icon(Icons.phone),
    //                 hintText: translate('Téléphone', signup_arabic, signup_english),
    //                 contentPadding: EdgeInsets.all(16),
    //                 border: OutlineInputBorder(
    //                   borderRadius: BorderRadius.all(Radius.circular(15)),
    //                 ),
    //               ),
    //               keyboardType: TextInputType.phone,
    //               controller: phoneController,
    //               validator: (value) {
    //                 if (value == null || value.isEmpty || value.length <= 8) {
    //                   return 'Veuillez entrer votre numéro de téléphone';
    //                 }
    //                 return null;
    //               },
    //             ),
    //             SizedBox(
    //               height: size.height * 0.02,
    //             ),
    //             TextFormField(
    //               style: const TextStyle(fontSize: 16),
    //               decoration: InputDecoration(
    //                 prefixIcon: Icon(Icons.email),
    //                 hintText: translate('Email', signup_arabic, signup_english),
    //                 contentPadding: EdgeInsets.all(16),
    //                 border: OutlineInputBorder(
    //                   borderRadius: BorderRadius.all(Radius.circular(15)),
    //                 ),
    //               ),
    //               controller: emailController,
    //               validator: (value) {
    //                 if (value == null || value.isEmpty || value.length < 4) {
    //                   return 'Veuillez entrer votre adresse e-mail';
    //                 } else if (!value.contains('@')) {
    //                   return 'Veuillez entrer une adresse e-mail valide';
    //                 }
    //                 return null;
    //               },
    //             ),
    //             SizedBox(
    //               height: size.height * 0.02,
    //             ),
    //             TextFormField(
    //               style: const TextStyle(fontSize: 16),
    //               controller: passwordController,
    //               obscureText: !obscureText,
    //               decoration: InputDecoration(
    //                 prefixIcon: Icon(Icons.lock),
    //                 suffixIcon: IconButton(
    //                   icon: Icon(obscureText ? Icons.visibility : Icons.visibility_off),
    //                   onPressed: () {
    //                     setState(() {
    //                       obscureText = !obscureText;
    //                     });
    //                   },
    //                 ),
    //                 hintText: translate('Mot de passe', signup_arabic, signup_english),
    //                 contentPadding: EdgeInsets.all(16),
    //                 border: OutlineInputBorder(
    //                   borderRadius: BorderRadius.all(Radius.circular(15)),
    //                 ),
    //               ),
    //               validator: (value) {
    //                 if (value == null || value.isEmpty || value.length < 2) {
    //                   return 'Veuillez entrer un mot de passe';
    //                 } else if (value.length < 7) {
    //                   return 'Veuillez entrer au moins 8 caractères';
    //                 }
    //                 return null;
    //               },
    //             ),
    //             SizedBox(
    //               height: size.height * 0.02,
    //             ),
    //             TextFormField(
    //               style: const TextStyle(fontSize: 16),
    //               controller: confirmPasswordController,
    //               obscureText: !obscureText2,
    //               decoration: InputDecoration(
    //                 prefixIcon: Icon(Icons.lock),
    //                 suffixIcon: IconButton(
    //                   icon: Icon(obscureText2 ? Icons.visibility : Icons.visibility_off),
    //                   onPressed: () {
    //                     setState(() {
    //                       obscureText2 = !obscureText2;
    //                     });
    //                   },
    //                 ),
    //                 hintText: translate('Confirmer le mot de passe', signup_arabic, signup_english),
    //                 contentPadding: EdgeInsets.all(16),
    //                 border: OutlineInputBorder(
    //                   borderRadius: BorderRadius.all(Radius.circular(15)),
    //                 ),
    //               ),
    //               validator: (value) {
    //                 if (value == null || value.isEmpty || value.length < 2) {
    //                   return 'Veuillez confirmer votre mot de passe';
    //                 } else if (value != passwordController.text) {
    //                   return 'Les mots de passe ne correspondent pas';
    //                 }
    //                 return null;
    //               },
    //             ),
    //             SizedBox(
    //               height: size.height * 0.02,
    //             ),
    //             if (!client)
    //               Column(children: [
    //                 Container(
    //                   padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
    //                   margin: const EdgeInsets.symmetric(horizontal: 25),
    //                   /*  decoration: BoxDecoration(
    //         borderRadius: BorderRadius.circular(15),
    //         border: Border.all(color: Colors.black),
    //       ),*/
    //                   child: Column(
    //                     crossAxisAlignment: CrossAxisAlignment.start,
    //                     children: [
    //                       /*    SizedBox(
    //                         height: size.height * 0.02,
    //                       ),*/
    //                       Center(
    //                         child: Text(
    //                           translate('Êtes-vous une entreprise ?', AllArabic, AllEnglish),
    //                           style: TextStyle(fontSize: 16),
    //                         ),
    //                       ),
    //                       //  SizedBox(height: 10),
    //                       Row(
    //                         mainAxisAlignment: MainAxisAlignment.center,
    //                         children: [
    //                           Checkbox(
    //                             activeColor: Color(0xFF005187),
    //                             value: protrue,
    //                             onChanged: (value) {
    //                               setState(() {
    //                                 protrue = value!;
    //                                 profalse = !value;
    //                               });
    //                             },
    //                           ),
    //                           Text(
    //                             translate('Oui', AllArabic, AllEnglish),
    //                             style: TextStyle(fontSize: 16),
    //                           ),
    //                           SizedBox(width: 20), // Adding space between checkbox and text
    //                           Checkbox(
    //                             activeColor: Color(0xFF005187),
    //                             value: profalse,
    //                             onChanged: (value) {
    //                               setState(() {
    //                                 profalse = value!;
    //                                 protrue = !value;
    //                               });
    //                             },
    //                           ),
    //                           Text(
    //                             translate('Non', AllArabic, AllEnglish),
    //                             style: TextStyle(fontSize: 16),
    //                           ),
    //                         ],
    //                       ),
    //                       // SizedBox(height: 10),
    //                       Container(
    //                         padding: const EdgeInsets.symmetric(horizontal: 5),
    //                         child: TextField(
    //                           controller: ICEPRO,
    //                           enabled: protrue,
    //                           decoration: InputDecoration(
    //                             hintText: translate('Entrer ICE', AllArabic, AllEnglish),
    //                             contentPadding: EdgeInsets.all(16),
    //                             border: OutlineInputBorder(
    //                               borderRadius: BorderRadius.all(Radius.circular(15)),
    //                             ),
    //                             fillColor: protrue ? Colors.white : Colors.grey[200],
    //                             filled: true,
    //                           ),
    //                         ),
    //                       ),
    //                     ],
    //                   ),
    //                 ),
    //                 TextFormField(
    //                   style: const TextStyle(fontSize: 16),
    //                   controller: price,
    //                   keyboardType: TextInputType.number,
    //                   decoration: InputDecoration(
    //                     prefixIcon: Icon(Icons.monetization_on),
    //                     hintText: translate('Prix / heure', AllArabic, AllEnglish),
    //                     contentPadding: EdgeInsets.all(16),
    //                     border: OutlineInputBorder(
    //                       borderRadius: BorderRadius.all(Radius.circular(15)),
    //                     ),
    //                   ),
    //                   validator: (value) {
    //                     if (value == null || value.isEmpty || value.length < 2) {
    //                       return 'Veuillez confirmer votre Prix';
    //                     }
    //                     return null;
    //                   },
    //                 ),
    //                 SizedBox(
    //                   height: size.height * 0.02,
    //                 ),
    //                 Container(
    //                   height: 60,
    //                   child: DropdownButtonFormField<City>(
    //                     decoration: InputDecoration(
    //                       labelText: translate('Les villes', AllArabic, AllEnglish),
    //                       border: OutlineInputBorder(
    //                         borderRadius: BorderRadius.circular(12),
    //                       ),
    //                     ),
    //                     value: selectedcity,
    //                     items: moroccanCities.map<DropdownMenuItem<City>>((City value) {
    //                       return DropdownMenuItem<City>(
    //                         value: value,
    //                         child: Padding(
    //                           padding: const EdgeInsets.symmetric(horizontal: 8.0),
    //                           child: Text(selectedLanguage == "English"
    //                               ? value.nameEN
    //                               : selectedLanguage == "Arabic"
    //                                   ? value.nameAR
    //                                   : value.name),
    //                         ),
    //                       );
    //                     }).toList(),
    //                     onChanged: (value) {
    //                       setState(() {
    //                         if (value != null) {
    //                           selectedcity = value;
    //                         }
    //                       });
    //                     },
    //                   ),
    //                 ),
    //                 SizedBox(
    //                   height: size.height * 0.02,
    //                 ),
    //                 Container(
    //                   height: 60,
    //                   child: DropdownButtonFormField<Category>(
    //                     decoration: InputDecoration(
    //                       labelText: translate('Spécialité', AllArabic, AllEnglish),
    //                       border: OutlineInputBorder(
    //                         borderRadius: BorderRadius.circular(12),
    //                       ),
    //                     ),
    //                     value: Categorie,
    //                     items: allCategories.map<DropdownMenuItem<Category>>(
    //                       (Category value) {
    //                         return DropdownMenuItem<Category>(
    //                           value: value,
    //                           child: Padding(
    //                             padding: const EdgeInsets.symmetric(horizontal: 8.0),
    //                             child: Text(selectedLanguage == "English"
    //                                 ? value.labelEN
    //                                 : selectedLanguage == "Arabic"
    //                                     ? value.labelAR
    //                                     : value.label),
    //                           ),
    //                         );
    //                       },
    //                     ).toList(),
    //                     onChanged: (Category? value) {
    //                       List_metier = [];
    //                       Metier = null;
    //                       fetchmetier(value!.id);

    //                       setState(() {
    //                         Categorie = value;
    //                       });
    //                     },
    //                   ),
    //                 ),
    //                 if (List_metier.isNotEmpty)
    //                   SizedBox(
    //                     height: size.height * 0.02,
    //                   ),
    //                 if (List_metier.isNotEmpty)
    //                   Container(
    //                     height: 60,
    //                     child: DropdownButtonFormField<Category>(
    //                       decoration: InputDecoration(
    //                         labelText: translate('Metier', AllArabic, AllEnglish),
    //                         border: OutlineInputBorder(
    //                           borderRadius: BorderRadius.circular(12),
    //                         ),
    //                       ),
    //                       value: Metier,
    //                       items: List_metier.map<DropdownMenuItem<Category>>(
    //                         (Category value) {
    //                           return DropdownMenuItem<Category>(
    //                             value: value,
    //                             child: Padding(
    //                               padding: const EdgeInsets.symmetric(horizontal: 8.0),
    //                               child: Text(value.label),
    //                             ),
    //                           );
    //                         },
    //                       ).toList(),
    //                       onChanged: (Category? value) {
    //                         setState(() {
    //                           Metier = value;
    //                         });
    //                       },
    //                     ),
    //                   ),
    //                 SizedBox(
    //                   height: 8,
    //                 ),
    //                 GooglePlaceAutoCompleteTextField(
    //                   textEditingController: adresseController,
    //                   googleAPIKey: "AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc",
    //                   inputDecoration: InputDecoration(),
    //                   debounceTime: 800,
    //                   countries: ["ma"],
    //                   isLatLngRequired: true,
    //                   getPlaceDetailWithLatLng: (Prediction prediction) {
    //                     print("placeDetails" + prediction.lng.toString());
    //                     setState(() {
    //                       try {
    //                         currentPosition = LatLng(
    //                           double.parse(prediction.lat!),
    //                           double.parse(prediction.lng!),
    //                         );
    //                         getAddressFromCoordinates(currentPosition.latitude, currentPosition.longitude);
    //                         print("Latitude: ${currentPosition.latitude}, Longitude: ${currentPosition.longitude}");
    //                       } catch (e) {
    //                         print("Error parsing latitude and longitude: $e");
    //                       }
    //                     });
    //                   },

    //                   /* itmClick: (Prediction prediction) {
    //      controller.text=prediction.description;
    //       controller.selection = TextSelection.fromPosition(TextPosition(offset: prediction.description.length));
    //     },*/
    //                   itemClick: (Prediction prediction) {
    //                     adresseController.text = prediction.description ?? '';
    //                     adresseController.selection = TextSelection.fromPosition(TextPosition(offset: prediction.description!.length));
    //                   },
    //                   itemBuilder: (context, index, Prediction prediction) {
    //                     return Container(
    //                       padding: EdgeInsets.all(10),
    //                       child: Row(
    //                         children: [
    //                           Icon(Icons.location_on),
    //                           SizedBox(
    //                             width: 7,
    //                           ),
    //                           Expanded(child: Text("${prediction.description ?? ""}"))
    //                         ],
    //                       ),
    //                     );
    //                   },
    //                   // if you want to add seperator between list items
    //                   seperatedBuilder: Divider(),
    //                   // want to show close icon
    //                   isCrossBtnShown: true,
    //                   // optional container padding
    //                   containerHorizontalPadding: 10,
    //                 ),
    //                 /*TextFormField(
    //                   controller: adresseController,
    //                   maxLines: 3,
    //                   minLines: 1,
    //                   decoration: InputDecoration(
    //                     hintText: translate("Adresse", AllArabic, AllEnglish),
    //                     contentPadding:
    //                         EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    //                     border: OutlineInputBorder(
    //                       borderRadius: BorderRadius.circular(8),
    //                     ),
    //                   ),
    //                 ),*/
    //                 SizedBox(
    //                   height: 8,
    //                 ),
    //                 Container(
    //                     height: 150,
    //                     decoration: BoxDecoration(
    //                       borderRadius: BorderRadius.circular(15), // Adjust the radius as needed
    //                       boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5.0)],
    //                     ),
    //                     child: ClipRRect(
    //                       borderRadius: BorderRadius.circular(15), // Same radius as decoration
    //                       child: GoogleMap(
    //                         onMapCreated: (controller) {
    //                           mapController = controller;
    //                         },
    //                         onTap: _onMapTap,
    //                         initialCameraPosition: CameraPosition(
    //                           target: currentPosition,
    //                           zoom: 13,
    //                         ),
    //                         myLocationEnabled: true,
    //                         myLocationButtonEnabled: true,
    //                         markers: {
    //                           Marker(
    //                             markerId: MarkerId('current_position'),
    //                             position: currentPosition,
    //                             onDragEnd: (newPosition) {
    //                               setState(() {
    //                                 currentPosition = newPosition;
    //                               });
    //                             },
    //                             infoWindow: InfoWindow(
    //                               title: 'Current Location',
    //                               snippet: adresseController.text,
    //                             ),
    //                           ),
    //                         },
    //                       ),
    //                     )),
    //                 SizedBox(
    //                   height: 8,
    //                 ),
    //                 if (!protrue)
    //                   Container(
    //                       margin: EdgeInsets.symmetric(vertical: 8.0),
    //                       padding: EdgeInsets.all(8.0),
    //                       decoration: BoxDecoration(
    //                         borderRadius: BorderRadius.circular(12.0),
    //                         border: Border.all(
    //                           color: Colors.grey.withOpacity(0.5),
    //                         ),
    //                       ),
    //                       child: Row(
    //                         children: [
    //                           Text(translate("Photo recto de la CIN", AllArabic, AllEnglish)),
    //                           SizedBox(
    //                             width: 20,
    //                           ),
    //                           GestureDetector(
    //                             onTap: () => _getImage(0, true),
    //                             child: Container(
    //                                 //    width: 100,
    //                                 margin: EdgeInsets.all(8.0),
    //                                 child: CINfront != null
    //                                     ? ClipRRect(
    //                                         borderRadius: BorderRadius.circular(12.0),
    //                                         child: CINfront!.path.endsWith('.pdf') // Check if it's a PDF
    //                                             ? Container(
    //                                                 width: MediaQuery.of(context).size.width - 250,
    //                                                 child: Text(
    //                                                   '${CINfront!.path.split('/').last}',
    //                                                   style: TextStyle(
    //                                                     fontSize: 12,
    //                                                     fontWeight: FontWeight.bold,
    //                                                     color: Colors.red,
    //                                                   ),
    //                                                   maxLines: 1,
    //                                                   overflow: TextOverflow.ellipsis,
    //                                                 ),
    //                                               )
    //                                             : Container(
    //                                                 height: 100,
    //                                                 width: 100,
    //                                                 child: Image.file(
    //                                                   CINfront!,
    //                                                   fit: BoxFit.cover,
    //                                                 )),
    //                                       )
    //                                     : Container(
    //                                         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    //                                         decoration: BoxDecoration(
    //                                           color: Colors.grey[200],
    //                                           borderRadius: BorderRadius.circular(12.0),
    //                                           boxShadow: [
    //                                             BoxShadow(
    //                                               color: Colors.grey.withOpacity(0.3),
    //                                               spreadRadius: 2,
    //                                               blurRadius: 5,
    //                                               offset: Offset(0, 2),
    //                                             ),
    //                                           ],
    //                                         ),
    //                                         child: Center(
    //                                           child: Icon(
    //                                             Icons.image_outlined,
    //                                             size: 20,
    //                                             color: Colors.grey[500],
    //                                           ),
    //                                         ),
    //                                       )),
    //                           ),
    //                         ],
    //                       )),
    //                 if (!protrue)
    //                   Container(
    //                       margin: EdgeInsets.symmetric(vertical: 8.0),
    //                       padding: EdgeInsets.all(8.0),
    //                       decoration: BoxDecoration(
    //                         borderRadius: BorderRadius.circular(12.0),
    //                         border: Border.all(
    //                           color: Colors.grey.withOpacity(0.5),
    //                         ),
    //                       ),
    //                       child: Row(
    //                         children: [
    //                           Text(translate("Photo verso de la CIN", AllArabic, AllEnglish)),
    //                           SizedBox(
    //                             width: 20,
    //                           ),
    //                           GestureDetector(
    //                             onTap: () => _getImage(1, true),
    //                             child: Container(
    //                                 //    width: 100,
    //                                 margin: EdgeInsets.all(8.0),
    //                                 child: CINback != null
    //                                     ? ClipRRect(
    //                                         borderRadius: BorderRadius.circular(12.0),
    //                                         child: CINback!.path.endsWith('.pdf') // Check if it's a PDF
    //                                             ? Container(
    //                                                 width: MediaQuery.of(context).size.width - 250,
    //                                                 child: Text(
    //                                                   '${CINback!.path.split('/').last}',
    //                                                   style: TextStyle(
    //                                                     fontSize: 12,
    //                                                     fontWeight: FontWeight.bold,
    //                                                     color: Colors.red,
    //                                                   ),
    //                                                   maxLines: 1,
    //                                                   overflow: TextOverflow.ellipsis,
    //                                                 ),
    //                                               )
    //                                             : Container(
    //                                                 height: 100,
    //                                                 width: 100,
    //                                                 child: Image.file(
    //                                                   CINback!,
    //                                                   fit: BoxFit.cover,
    //                                                 )),
    //                                       )
    //                                     : Container(
    //                                         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    //                                         decoration: BoxDecoration(
    //                                           color: Colors.grey[200],
    //                                           borderRadius: BorderRadius.circular(12.0),
    //                                           boxShadow: [
    //                                             BoxShadow(
    //                                               color: Colors.grey.withOpacity(0.3),
    //                                               spreadRadius: 2,
    //                                               blurRadius: 5,
    //                                               offset: Offset(0, 2),
    //                                             ),
    //                                           ],
    //                                         ),
    //                                         child: Center(
    //                                           child: Icon(
    //                                             Icons.image_outlined,
    //                                             size: 20,
    //                                             color: Colors.grey[500],
    //                                           ),
    //                                         ),
    //                                       )),
    //                           ),
    //                         ],
    //                       )),
    //                 Container(
    //                     margin: EdgeInsets.symmetric(vertical: 8.0),
    //                     padding: EdgeInsets.all(8.0),
    //                     decoration: BoxDecoration(
    //                       borderRadius: BorderRadius.circular(12.0),
    //                       border: Border.all(
    //                         color: Colors.grey.withOpacity(0.5),
    //                       ),
    //                     ),
    //                     child: Row(
    //                       children: [
    //                         Text(translate("Photo de profil", AllArabic, AllEnglish)),
    //                         SizedBox(
    //                           width: 20,
    //                         ),
    //                         GestureDetector(
    //                           onTap: () => _getImage(2, false),
    //                           child: Container(
    //                               //    width: 100,
    //                               margin: EdgeInsets.all(8.0),
    //                               child: Profilepicture != null
    //                                   ? ClipRRect(
    //                                       borderRadius: BorderRadius.circular(12.0),
    //                                       child: Profilepicture!.path.endsWith('.pdf') // Check if it's a PDF
    //                                           ? Container(
    //                                               width: MediaQuery.of(context).size.width - 250,
    //                                               child: Text(
    //                                                 '${Profilepicture!.path.split('/').last}',
    //                                                 style: TextStyle(
    //                                                   fontSize: 12,
    //                                                   fontWeight: FontWeight.bold,
    //                                                   color: Colors.red,
    //                                                 ),
    //                                                 maxLines: 1,
    //                                                 overflow: TextOverflow.ellipsis,
    //                                               ),
    //                                             )
    //                                           : Container(
    //                                               height: 100,
    //                                               width: 100,
    //                                               child: Image.file(
    //                                                 Profilepicture!,
    //                                                 fit: BoxFit.cover,
    //                                               )),
    //                                     )
    //                                   : Container(
    //                                       padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    //                                       decoration: BoxDecoration(
    //                                         color: Colors.grey[200],
    //                                         borderRadius: BorderRadius.circular(12.0),
    //                                         boxShadow: [
    //                                           BoxShadow(
    //                                             color: Colors.grey.withOpacity(0.3),
    //                                             spreadRadius: 2,
    //                                             blurRadius: 5,
    //                                             offset: Offset(0, 2),
    //                                           ),
    //                                         ],
    //                                       ),
    //                                       child: Center(
    //                                         child: Icon(
    //                                           Icons.image_outlined,
    //                                           size: 20,
    //                                           color: Colors.grey[500],
    //                                         ),
    //                                       ),
    //                                     )),
    //                         ),
    //                       ],
    //                     )),
    //                 if (Categorie != null && Categorie!.label == "Livraison")
    //                   Container(
    //                       margin: EdgeInsets.symmetric(vertical: 8.0),
    //                       padding: EdgeInsets.all(8.0),
    //                       decoration: BoxDecoration(
    //                         borderRadius: BorderRadius.circular(12.0),
    //                         border: Border.all(
    //                           color: Colors.grey.withOpacity(0.5),
    //                         ),
    //                       ),
    //                       child: Row(
    //                         children: [
    //                           Text(translate("Photo de la carte grise", AllArabic, AllEnglish)),
    //                           SizedBox(
    //                             width: 20,
    //                           ),
    //                           GestureDetector(
    //                             onTap: () => _getImage(3, true),
    //                             child: Container(
    //                                 //    width: 100,
    //                                 margin: EdgeInsets.all(8.0),
    //                                 child: cartegris != null
    //                                     ? ClipRRect(
    //                                         borderRadius: BorderRadius.circular(12.0),
    //                                         child: cartegris!.path.endsWith('.pdf') // Check if it's a PDF
    //                                             ? Container(
    //                                                 width: MediaQuery.of(context).size.width - 250,
    //                                                 child: Text(
    //                                                   '${cartegris!.path.split('/').last}',
    //                                                   style: TextStyle(
    //                                                     fontSize: 12,
    //                                                     fontWeight: FontWeight.bold,
    //                                                     color: Colors.red,
    //                                                   ),
    //                                                   maxLines: 1,
    //                                                   overflow: TextOverflow.ellipsis,
    //                                                 ),
    //                                               )
    //                                             : Container(
    //                                                 height: 100,
    //                                                 width: 100,
    //                                                 child: Image.file(
    //                                                   cartegris!,
    //                                                   fit: BoxFit.cover,
    //                                                 )),
    //                                       )
    //                                     : Container(
    //                                         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    //                                         decoration: BoxDecoration(
    //                                           color: Colors.grey[200],
    //                                           borderRadius: BorderRadius.circular(12.0),
    //                                           boxShadow: [
    //                                             BoxShadow(
    //                                               color: Colors.grey.withOpacity(0.3),
    //                                               spreadRadius: 2,
    //                                               blurRadius: 5,
    //                                               offset: Offset(0, 2),
    //                                             ),
    //                                           ],
    //                                         ),
    //                                         child: Center(
    //                                           child: Icon(
    //                                             Icons.image_outlined,
    //                                             size: 20,
    //                                             color: Colors.grey[500],
    //                                           ),
    //                                         ),
    //                                       )),
    //                           ),
    //                         ],
    //                       )),
    //                 if (Categorie != null && Categorie!.label == "Livraison")
    //                   Container(
    //                       margin: EdgeInsets.symmetric(vertical: 8.0),
    //                       padding: EdgeInsets.all(8.0),
    //                       decoration: BoxDecoration(
    //                         borderRadius: BorderRadius.circular(12.0),
    //                         border: Border.all(
    //                           color: Colors.grey.withOpacity(0.5),
    //                         ),
    //                       ),
    //                       child: Row(
    //                         children: [
    //                           Text(translate("Photo du permis de conduire", AllArabic, AllEnglish)),
    //                           SizedBox(
    //                             width: 20,
    //                           ),
    //                           GestureDetector(
    //                             onTap: () => _getImage(4, true),
    //                             child: Container(
    //                                 //    width: 100,
    //                                 margin: EdgeInsets.all(8.0),
    //                                 child: permi != null
    //                                     ? ClipRRect(
    //                                         borderRadius: BorderRadius.circular(12.0),
    //                                         child: permi!.path.endsWith('.pdf') // Check if it's a PDF
    //                                             ? Container(
    //                                                 width: MediaQuery.of(context).size.width - 250,
    //                                                 child: Text(
    //                                                   '${permi!.path.split('/').last}',
    //                                                   style: TextStyle(
    //                                                     fontSize: 12,
    //                                                     fontWeight: FontWeight.bold,
    //                                                     color: Colors.red,
    //                                                   ),
    //                                                   maxLines: 1,
    //                                                   overflow: TextOverflow.ellipsis,
    //                                                 ),
    //                                               )
    //                                             : Container(
    //                                                 height: 100,
    //                                                 width: 100,
    //                                                 child: Image.file(
    //                                                   permi!,
    //                                                   fit: BoxFit.cover,
    //                                                 )),
    //                                       )
    //                                     : Container(
    //                                         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    //                                         decoration: BoxDecoration(
    //                                           color: Colors.grey[200],
    //                                           borderRadius: BorderRadius.circular(12.0),
    //                                           boxShadow: [
    //                                             BoxShadow(
    //                                               color: Colors.grey.withOpacity(0.3),
    //                                               spreadRadius: 2,
    //                                               blurRadius: 5,
    //                                               offset: Offset(0, 2),
    //                                             ),
    //                                           ],
    //                                         ),
    //                                         child: Center(
    //                                           child: Icon(
    //                                             Icons.image_outlined,
    //                                             size: 20,
    //                                             color: Colors.grey[500],
    //                                           ),
    //                                         ),
    //                                       )),
    //                           ),
    //                         ],
    //                       )),
    //                 SizedBox(
    //                   height: size.height * 0.02,
    //                 ),
    //                 Row(
    //                   children: [
    //                     Checkbox(
    //                       activeColor: Color(0xFF005187),
    //                       value: instantane,
    //                       onChanged: (value) {
    //                         setState(() {
    //                           instantane = value!;
    //                         });
    //                       },
    //                     ),
    //                     Text(
    //                       translate('Candidature Instantanée', AllArabic, AllEnglish),
    //                       style: TextStyle(fontSize: 16),
    //                     ),
    //                   ],
    //                 ),
    //               ]),
    //             SizedBox(
    //               height: size.height * 0.02,
    //             ),
    //             Row(
    //               children: [
    //                 Checkbox(
    //                   activeColor: Color(0xFF005187),
    //                   value: acceptConditions,
    //                   onChanged: (value) {
    //                     setState(() {
    //                       acceptConditions = value!;
    //                     });
    //                   },
    //                 ),
    //                 Text(
    //                   translate("J'accepte les conditions", signup_arabic, signup_english),
    //                   style: TextStyle(fontSize: 16),
    //                 ),
    //               ],
    //             ),
    //             SizedBox(
    //               width: 10,
    //               height: 15,
    //             ),
    //             isLoading
    //                 ? Center(
    //                     child: Container(
    //                     width: 30,
    //                     height: 30,
    //                     child: CircularProgressIndicator(
    //                       strokeWidth: 3,
    //                       valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF005187)),
    //                     ),
    //                   ))
    //                 : ElevatedButton(
    //                     style: ButtonStyle(
    //                       backgroundColor: MaterialStateProperty.all(const Color(0xFF005187)),
    //                       shape: MaterialStateProperty.all(
    //                         RoundedRectangleBorder(
    //                           borderRadius: BorderRadius.circular(15),
    //                         ),
    //                       ),
    //                       minimumSize: MaterialStateProperty.all(Size(double.infinity, 50)),
    //                     ),
    //                     onPressed: () async {
    //                       if (_formKey.currentState!.validate()) {
    //                         setState(() {
    //                           isLoading = true;
    //                         });
    //                         if (client == true) {
    //                           await saveUser();
    //                         } else {
    //                           await savePrestataire();
    //                         }
    //                       } else {
    //                         AudioPlayer player = AudioPlayer();
    //                         await player.setAsset("assets/error-notification-banjo-45430.wav");
    //                         player.play();
    //                       }
    //                     },
    //                     child: Text(
    //                       translate('S\'inscrire', signup_arabic, signup_english),
    //                       style: TextStyle(fontSize: 18),
    //                     ),
    //                   ),
    //             SizedBox(
    //               height: size.height * 0.02,
    //             ),
    //             /* OutlinedButton(
    //               onPressed: () {
    //                 // Implement Google authentication logic
    //               },
    //               style: ButtonStyle(
    //                 shape: MaterialStateProperty.all(
    //                   RoundedRectangleBorder(
    //                     borderRadius: BorderRadius.circular(15),
    //                   ),
    //                 ),
    //               ),
    //               child: Row(
    //                 mainAxisAlignment: MainAxisAlignment.center,
    //                 children: [
    //                   Image.asset(
    //                     'Assets/download-removebg-preview (26).png',
    //                     height: 24,
    //                     width: 24,
    //                   ),
    //                   const SizedBox(width: 10),
    //                   Text(
    //                     selectedLanguage == "English"
    //                         ? translate(
    //                             'S\'inscrire avec Google', signup_arabic , signup_english)
    //                         : selectedLanguage == "Arabic"
    //                             ? translate(
    //                                 'S\'inscrire avec Google', signup_arabic)
    //                             : 'S\'inscrire avec Google',
    //                     style: TextStyle(fontSize: 16),
    //                   ),
    //                 ],
    //               ),
    //             ),*/
    //             SizedBox(
    //               height: size.height * 0.03,
    //             ),
    //             Center(
    //                 child: GestureDetector(
    //               onTap: () async {
    //                 nameController.clear();
    //                 phoneController.clear();
    //                 emailController.clear();
    //                 passwordController.clear();
    //                 confirmPasswordController.clear();
    //                 _formKey.currentState?.reset();
    //                 if (widget.comes) {
    //                   Navigator.pop(context);
    //                 } else {
    //                   Navigator.pushReplacement(
    //                     context,
    //                     MaterialPageRoute(builder: (context) => LoginView(comes: false)),
    //                   );
    //                 }
    //               },
    //               child: RichText(
    //                 text: TextSpan(
    //                   text: translate('Déjà un compte?', signup_arabic, signup_english),
    //                   style: const TextStyle(fontSize: 16, color: Colors.black),
    //                   children: [
    //                     const TextSpan(
    //                       text: " ",
    //                       style: TextStyle(
    //                         fontSize: 16,
    //                         color: Color(0xFF005187),
    //                         fontWeight: FontWeight.bold,
    //                       ),
    //                     ),
    //                     TextSpan(
    //                       text: translate("Se connecter", signup_arabic, signup_english),
    //                       style: TextStyle(
    //                         fontSize: 16,
    //                         color: Color(0xFF005187),
    //                         fontWeight: FontWeight.bold,
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //               ),
    //             )),
    //             const SizedBox(
    //               height: 20,
    //             )
    //           ],
    //         ),
    //       ),
    //     ),
  }

  _buildAddressInfoStep() {
    var size = MediaQuery.of(context).size;
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 60,
          child: DropdownButtonFormField<City>(
            decoration: InputDecoration(
              labelText: translate('Les villes', AllArabic, AllEnglish),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            value: selectedcity,
            items: moroccanCities.map<DropdownMenuItem<City>>((City value) {
              return DropdownMenuItem<City>(
                value: value,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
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
                if (value != null) {
                  selectedcity = value;
                }
              });
            },
          ),
        ),
        SizedBox(
          height: 8,
        ),
        GooglePlaceAutoCompleteTextField(
          textEditingController: adresseController,
          googleAPIKey: "AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc",
          inputDecoration: InputDecoration(),
          debounceTime: 800,
          countries: ["ma"],
          isLatLngRequired: true,
          getPlaceDetailWithLatLng: (Prediction prediction) {
            print("placeDetails" + prediction.lng.toString());
            setState(() {
              try {
                currentPosition = LatLng(
                  double.parse(prediction.lat!),
                  double.parse(prediction.lng!),
                );
                getAddressFromCoordinates(
                    currentPosition.latitude, currentPosition.longitude);
                print(
                    "Latitude: ${currentPosition.latitude}, Longitude: ${currentPosition.longitude}");
              } catch (e) {
                print("Error parsing latitude and longitude: $e");
              }
            });
          },

          /* itmClick: (Prediction prediction) {
         controller.text=prediction.description;
          controller.selection = TextSelection.fromPosition(TextPosition(offset: prediction.description.length));
        },*/
          itemClick: (Prediction prediction) {
            adresseController.text = prediction.description ?? '';
            adresseController.selection = TextSelection.fromPosition(
                TextPosition(offset: prediction.description!.length));
          },
          itemBuilder: (context, index, Prediction prediction) {
            return Container(
              padding: EdgeInsets.all(10),
              child: Row(
                children: [
                  Icon(Icons.location_on),
                  SizedBox(
                    width: 7,
                  ),
                  Expanded(child: Text("${prediction.description ?? ""}"))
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
        /*TextFormField(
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
                    ),*/
        SizedBox(
          height: 8,
        ),
        Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(15), // Adjust the radius as needed
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5.0)],
            ),
            child: ClipRRect(
              borderRadius:
                  BorderRadius.circular(15), // Same radius as decoration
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
        if (!protrue)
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
                      "Photo recto de la CIN", AllArabic, AllEnglish)),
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
                                borderRadius: BorderRadius.circular(12.0),
                                child: CINfront!.path
                                        .endsWith('.pdf') // Check if it's a PDF
                                    ? Container(
                                        width:
                                            MediaQuery.of(context).size.width -
                                                250,
                                        child: Text(
                                          '${CINfront!.path.split('/').last}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                  borderRadius: BorderRadius.circular(12.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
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
        if (!protrue)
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
                      "Photo verso de la CIN", AllArabic, AllEnglish)),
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
                                borderRadius: BorderRadius.circular(12.0),
                                child: CINback!.path
                                        .endsWith('.pdf') // Check if it's a PDF
                                    ? Container(
                                        width:
                                            MediaQuery.of(context).size.width -
                                                250,
                                        child: Text(
                                          '${CINback!.path.split('/').last}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                  borderRadius: BorderRadius.circular(12.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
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
                  Text(translate(
                      "Photo de la carte grise", AllArabic, AllEnglish)),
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
                                borderRadius: BorderRadius.circular(12.0),
                                child: cartegris!.path
                                        .endsWith('.pdf') // Check if it's a PDF
                                    ? Container(
                                        width:
                                            MediaQuery.of(context).size.width -
                                                250,
                                        child: Text(
                                          '${cartegris!.path.split('/').last}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                  borderRadius: BorderRadius.circular(12.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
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
                  Text(translate(
                      "Photo du permis de conduire", AllArabic, AllEnglish)),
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
                                borderRadius: BorderRadius.circular(12.0),
                                child: permi!.path
                                        .endsWith('.pdf') // Check if it's a PDF
                                    ? Container(
                                        width:
                                            MediaQuery.of(context).size.width -
                                                250,
                                        child: Text(
                                          '${permi!.path.split('/').last}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                  borderRadius: BorderRadius.circular(12.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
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
      ],
    );
  }

  _buildCompanyInfoStep() {
    var size = MediaQuery.of(context).size;
    return Form(
      key: _formKey2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Theme.of(context).primaryColor,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /*    SizedBox(
                              height: size.height * 0.02,
                            ),*/
                Text(
                  translate(
                      'Êtes-vous une entreprise ?', AllArabic, AllEnglish),
                  style: TextStyle(fontSize: 16),
                ),
                //  SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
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
                        width: 20), // Adding space between checkbox and text
                    Checkbox(
                      activeColor: Color(0xFF005187),
                      value: profalse,
                      onChanged: (value) {
                        setState(() {
                          profalse = value!;
                          protrue = !value;
                          if (value) {
                            ICEPRO.clear();
                          }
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
                  child: TextFormField(
                    controller: ICEPRO,
                    enabled: protrue,
                    decoration: InputDecoration(
                      hintText: translate('Entrer ICE', AllArabic, AllEnglish),
                      contentPadding: EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      fillColor: protrue ? Colors.white : Colors.grey[200],
                      filled: true,
                    ),
                    validator: (value) {
                      if (!protrue) {
                        return null;
                      }
                      if (value == null || value.isEmpty || value.length < 2) {
                        return 'Veuillez confirmer votre ICE';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: size.height * 0.02,
          ),
          TextFormField(
            style: const TextStyle(fontSize: 16),
            controller: price,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.monetization_on),
              hintText: translate('Prix / heure', AllArabic, AllEnglish),
              contentPadding: EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty || value.length < 2) {
                return 'Veuillez confirmer votre Prix';
              }
              return null;
            },
          ),
          SizedBox(
            height: size.height * 0.02,
          ),
          Container(
            height: 60,
            child: DropdownButtonFormField<Category>(
              decoration: InputDecoration(
                labelText: translate('Spécialité', AllArabic, AllEnglish),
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
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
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
                Metier = null;
                fetchmetier(value!.id);

                setState(() {
                  Categorie = value;
                });
              },
            ),
          ),
          SizedBox(
            height: size.height * 0.02,
          ),
          if (metiersLoading)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: JumpingDots(
                color: Theme.of(context).primaryColor,
                verticalOffset: -5,
                radius: 5,
                numberOfDots: 3,
                animationDuration: const Duration(milliseconds: 200),
              ),
            ),

          if (!metiersLoading && Categorie != null && List_metier.isEmpty)
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                border: Border.all(color: Theme.of(context).primaryColor),
                borderRadius: BorderRadius.all(Radius.circular(10.0)),
              ),
              child: Text(translate(
                  "Il n'y a actuellement aucun emploi disponible dans la catégorie sélectionnée. Veuillez choisir une autre catégorie pour continuer.",
                  AllArabic,
                  AllEnglish)),
            ),
          if (!metiersLoading && Categorie != null && List_metier.isNotEmpty)
            Container(
              height: 60,
              child: DropdownButtonFormField<Category>(
                decoration: InputDecoration(
                  labelText: translate('Metier', AllArabic, AllEnglish),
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
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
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
                translate('Candidature Instantanée', AllArabic, AllEnglish),
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),

          // Container(
          //   height: 60,
          //   child: DropdownButtonFormField<City>(
          //     decoration: InputDecoration(
          //       labelText: translate('Les villes', AllArabic, AllEnglish),
          //       border: OutlineInputBorder(
          //         borderRadius: BorderRadius.circular(12),
          //       ),
          //     ),
          //     value: selectedcity,
          //     items: moroccanCities.map<DropdownMenuItem<City>>((City value) {
          //       return DropdownMenuItem<City>(
          //         value: value,
          //         child: Padding(
          //           padding: const EdgeInsets.symmetric(horizontal: 8.0),
          //           child: Text(selectedLanguage == "English"
          //               ? value.nameEN
          //               : selectedLanguage == "Arabic"
          //                   ? value.nameAR
          //                   : value.name),
          //         ),
          //       );
          //     }).toList(),
          //     onChanged: (value) {
          //       setState(() {
          //         if (value != null) {
          //           selectedcity = value;
          //         }
          //       });
          //     },
          //   ),
          // ),
          // if (List_metier.isNotEmpty)
          //   SizedBox(
          //     height: size.height * 0.02,
          //   ),
          // if (List_metier.isNotEmpty)
          //   Container(
          //     height: 60,
          //     child: DropdownButtonFormField<Category>(
          //       decoration: InputDecoration(
          //         labelText: translate('Metier', AllArabic, AllEnglish),
          //         border: OutlineInputBorder(
          //           borderRadius: BorderRadius.circular(12),
          //         ),
          //       ),
          //       value: Metier,
          //       items: List_metier.map<DropdownMenuItem<Category>>(
          //         (Category value) {
          //           return DropdownMenuItem<Category>(
          //             value: value,
          //             child: Padding(
          //               padding: const EdgeInsets.symmetric(horizontal: 8.0),
          //               child: Text(value.label),
          //             ),
          //           );
          //         },
          //       ).toList(),
          //       onChanged: (Category? value) {
          //         setState(() {
          //           Metier = value;
          //         });
          //       },
          //     ),
          //   ),
          // SizedBox(
          //   height: 8,
          // ),
          // GooglePlaceAutoCompleteTextField(
          //   textEditingController: adresseController,
          //   googleAPIKey: "AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc",
          //   inputDecoration: InputDecoration(),
          //   debounceTime: 800,
          //   countries: ["ma"],
          //   isLatLngRequired: true,
          //   getPlaceDetailWithLatLng: (Prediction prediction) {
          //     print("placeDetails" + prediction.lng.toString());
          //     setState(() {
          //       try {
          //         currentPosition = LatLng(
          //           double.parse(prediction.lat!),
          //           double.parse(prediction.lng!),
          //         );
          //         getAddressFromCoordinates(currentPosition.latitude, currentPosition.longitude);
          //         print("Latitude: ${currentPosition.latitude}, Longitude: ${currentPosition.longitude}");
          //       } catch (e) {
          //         print("Error parsing latitude and longitude: $e");
          //       }
          //     });
          //   },

          //   /* itmClick: (Prediction prediction) {
          //  controller.text=prediction.description;
          //   controller.selection = TextSelection.fromPosition(TextPosition(offset: prediction.description.length));
          // },*/
          //   itemClick: (Prediction prediction) {
          //     adresseController.text = prediction.description ?? '';
          //     adresseController.selection = TextSelection.fromPosition(TextPosition(offset: prediction.description!.length));
          //   },
          //   itemBuilder: (context, index, Prediction prediction) {
          //     return Container(
          //       padding: EdgeInsets.all(10),
          //       child: Row(
          //         children: [
          //           Icon(Icons.location_on),
          //           SizedBox(
          //             width: 7,
          //           ),
          //           Expanded(child: Text("${prediction.description ?? ""}"))
          //         ],
          //       ),
          //     );
          //   },
          //   // if you want to add seperator between list items
          //   seperatedBuilder: Divider(),
          //   // want to show close icon
          //   isCrossBtnShown: true,
          //   // optional container padding
          //   containerHorizontalPadding: 10,
          // ),
          // /*TextFormField(
          //               controller: adresseController,
          //               maxLines: 3,
          //               minLines: 1,
          //               decoration: InputDecoration(
          //                 hintText: translate("Adresse", AllArabic, AllEnglish),
          //                 contentPadding:
          //                     EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          //                 border: OutlineInputBorder(
          //                   borderRadius: BorderRadius.circular(8),
          //                 ),
          //               ),
          //             ),*/
          // SizedBox(
          //   height: 8,
          // ),
          // Container(
          //     height: 150,
          //     decoration: BoxDecoration(
          //       borderRadius: BorderRadius.circular(15), // Adjust the radius as needed
          //       boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5.0)],
          //     ),
          //     child: ClipRRect(
          //       borderRadius: BorderRadius.circular(15), // Same radius as decoration
          //       child: GoogleMap(
          //         onMapCreated: (controller) {
          //           mapController = controller;
          //         },
          //         onTap: _onMapTap,
          //         initialCameraPosition: CameraPosition(
          //           target: currentPosition,
          //           zoom: 13,
          //         ),
          //         myLocationEnabled: true,
          //         myLocationButtonEnabled: true,
          //         markers: {
          //           Marker(
          //             markerId: MarkerId('current_position'),
          //             position: currentPosition,
          //             onDragEnd: (newPosition) {
          //               setState(() {
          //                 currentPosition = newPosition;
          //               });
          //             },
          //             infoWindow: InfoWindow(
          //               title: 'Current Location',
          //               snippet: adresseController.text,
          //             ),
          //           ),
          //         },
          //       ),
          //     )),
          // SizedBox(
          //   height: 8,
          // ),
          // if (!protrue)
          //   Container(
          //       margin: EdgeInsets.symmetric(vertical: 8.0),
          //       padding: EdgeInsets.all(8.0),
          //       decoration: BoxDecoration(
          //         borderRadius: BorderRadius.circular(12.0),
          //         border: Border.all(
          //           color: Colors.grey.withOpacity(0.5),
          //         ),
          //       ),
          //       child: Row(
          //         children: [
          //           Text(translate("Photo recto de la CIN", AllArabic, AllEnglish)),
          //           SizedBox(
          //             width: 20,
          //           ),
          //           GestureDetector(
          //             onTap: () => _getImage(0, true),
          //             child: Container(
          //                 //    width: 100,
          //                 margin: EdgeInsets.all(8.0),
          //                 child: CINfront != null
          //                     ? ClipRRect(
          //                         borderRadius: BorderRadius.circular(12.0),
          //                         child: CINfront!.path.endsWith('.pdf') // Check if it's a PDF
          //                             ? Container(
          //                                 width: MediaQuery.of(context).size.width - 250,
          //                                 child: Text(
          //                                   '${CINfront!.path.split('/').last}',
          //                                   style: TextStyle(
          //                                     fontSize: 12,
          //                                     fontWeight: FontWeight.bold,
          //                                     color: Colors.red,
          //                                   ),
          //                                   maxLines: 1,
          //                                   overflow: TextOverflow.ellipsis,
          //                                 ),
          //                               )
          //                             : Container(
          //                                 height: 100,
          //                                 width: 100,
          //                                 child: Image.file(
          //                                   CINfront!,
          //                                   fit: BoxFit.cover,
          //                                 )),
          //                       )
          //                     : Container(
          //                         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          //                         decoration: BoxDecoration(
          //                           color: Colors.grey[200],
          //                           borderRadius: BorderRadius.circular(12.0),
          //                           boxShadow: [
          //                             BoxShadow(
          //                               color: Colors.grey.withOpacity(0.3),
          //                               spreadRadius: 2,
          //                               blurRadius: 5,
          //                               offset: Offset(0, 2),
          //                             ),
          //                           ],
          //                         ),
          //                         child: Center(
          //                           child: Icon(
          //                             Icons.image_outlined,
          //                             size: 20,
          //                             color: Colors.grey[500],
          //                           ),
          //                         ),
          //                       )),
          //           ),
          //         ],
          //       )),
          // if (!protrue)
          //   Container(
          //       margin: EdgeInsets.symmetric(vertical: 8.0),
          //       padding: EdgeInsets.all(8.0),
          //       decoration: BoxDecoration(
          //         borderRadius: BorderRadius.circular(12.0),
          //         border: Border.all(
          //           color: Colors.grey.withOpacity(0.5),
          //         ),
          //       ),
          //       child: Row(
          //         children: [
          //           Text(translate("Photo verso de la CIN", AllArabic, AllEnglish)),
          //           SizedBox(
          //             width: 20,
          //           ),
          //           GestureDetector(
          //             onTap: () => _getImage(1, true),
          //             child: Container(
          //                 //    width: 100,
          //                 margin: EdgeInsets.all(8.0),
          //                 child: CINback != null
          //                     ? ClipRRect(
          //                         borderRadius: BorderRadius.circular(12.0),
          //                         child: CINback!.path.endsWith('.pdf') // Check if it's a PDF
          //                             ? Container(
          //                                 width: MediaQuery.of(context).size.width - 250,
          //                                 child: Text(
          //                                   '${CINback!.path.split('/').last}',
          //                                   style: TextStyle(
          //                                     fontSize: 12,
          //                                     fontWeight: FontWeight.bold,
          //                                     color: Colors.red,
          //                                   ),
          //                                   maxLines: 1,
          //                                   overflow: TextOverflow.ellipsis,
          //                                 ),
          //                               )
          //                             : Container(
          //                                 height: 100,
          //                                 width: 100,
          //                                 child: Image.file(
          //                                   CINback!,
          //                                   fit: BoxFit.cover,
          //                                 )),
          //                       )
          //                     : Container(
          //                         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          //                         decoration: BoxDecoration(
          //                           color: Colors.grey[200],
          //                           borderRadius: BorderRadius.circular(12.0),
          //                           boxShadow: [
          //                             BoxShadow(
          //                               color: Colors.grey.withOpacity(0.3),
          //                               spreadRadius: 2,
          //                               blurRadius: 5,
          //                               offset: Offset(0, 2),
          //                             ),
          //                           ],
          //                         ),
          //                         child: Center(
          //                           child: Icon(
          //                             Icons.image_outlined,
          //                             size: 20,
          //                             color: Colors.grey[500],
          //                           ),
          //                         ),
          //                       )),
          //           ),
          //         ],
          //       )),
          // Container(
          //     margin: EdgeInsets.symmetric(vertical: 8.0),
          //     padding: EdgeInsets.all(8.0),
          //     decoration: BoxDecoration(
          //       borderRadius: BorderRadius.circular(12.0),
          //       border: Border.all(
          //         color: Colors.grey.withOpacity(0.5),
          //       ),
          //     ),
          //     child: Row(
          //       children: [
          //         Text(translate("Photo de profil", AllArabic, AllEnglish)),
          //         SizedBox(
          //           width: 20,
          //         ),
          //         GestureDetector(
          //           onTap: () => _getImage(2, false),
          //           child: Container(
          //               //    width: 100,
          //               margin: EdgeInsets.all(8.0),
          //               child: Profilepicture != null
          //                   ? ClipRRect(
          //                       borderRadius: BorderRadius.circular(12.0),
          //                       child: Profilepicture!.path.endsWith('.pdf') // Check if it's a PDF
          //                           ? Container(
          //                               width: MediaQuery.of(context).size.width - 250,
          //                               child: Text(
          //                                 '${Profilepicture!.path.split('/').last}',
          //                                 style: TextStyle(
          //                                   fontSize: 12,
          //                                   fontWeight: FontWeight.bold,
          //                                   color: Colors.red,
          //                                 ),
          //                                 maxLines: 1,
          //                                 overflow: TextOverflow.ellipsis,
          //                               ),
          //                             )
          //                           : Container(
          //                               height: 100,
          //                               width: 100,
          //                               child: Image.file(
          //                                 Profilepicture!,
          //                                 fit: BoxFit.cover,
          //                               )),
          //                     )
          //                   : Container(
          //                       padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          //                       decoration: BoxDecoration(
          //                         color: Colors.grey[200],
          //                         borderRadius: BorderRadius.circular(12.0),
          //                         boxShadow: [
          //                           BoxShadow(
          //                             color: Colors.grey.withOpacity(0.3),
          //                             spreadRadius: 2,
          //                             blurRadius: 5,
          //                             offset: Offset(0, 2),
          //                           ),
          //                         ],
          //                       ),
          //                       child: Center(
          //                         child: Icon(
          //                           Icons.image_outlined,
          //                           size: 20,
          //                           color: Colors.grey[500],
          //                         ),
          //                       ),
          //                     )),
          //         ),
          //       ],
          //     )),
          // if (Categorie != null && Categorie!.label == "Livraison")
          //   Container(
          //       margin: EdgeInsets.symmetric(vertical: 8.0),
          //       padding: EdgeInsets.all(8.0),
          //       decoration: BoxDecoration(
          //         borderRadius: BorderRadius.circular(12.0),
          //         border: Border.all(
          //           color: Colors.grey.withOpacity(0.5),
          //         ),
          //       ),
          //       child: Row(
          //         children: [
          //           Text(translate("Photo de la carte grise", AllArabic, AllEnglish)),
          //           SizedBox(
          //             width: 20,
          //           ),
          //           GestureDetector(
          //             onTap: () => _getImage(3, true),
          //             child: Container(
          //                 //    width: 100,
          //                 margin: EdgeInsets.all(8.0),
          //                 child: cartegris != null
          //                     ? ClipRRect(
          //                         borderRadius: BorderRadius.circular(12.0),
          //                         child: cartegris!.path.endsWith('.pdf') // Check if it's a PDF
          //                             ? Container(
          //                                 width: MediaQuery.of(context).size.width - 250,
          //                                 child: Text(
          //                                   '${cartegris!.path.split('/').last}',
          //                                   style: TextStyle(
          //                                     fontSize: 12,
          //                                     fontWeight: FontWeight.bold,
          //                                     color: Colors.red,
          //                                   ),
          //                                   maxLines: 1,
          //                                   overflow: TextOverflow.ellipsis,
          //                                 ),
          //                               )
          //                             : Container(
          //                                 height: 100,
          //                                 width: 100,
          //                                 child: Image.file(
          //                                   cartegris!,
          //                                   fit: BoxFit.cover,
          //                                 )),
          //                       )
          //                     : Container(
          //                         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          //                         decoration: BoxDecoration(
          //                           color: Colors.grey[200],
          //                           borderRadius: BorderRadius.circular(12.0),
          //                           boxShadow: [
          //                             BoxShadow(
          //                               color: Colors.grey.withOpacity(0.3),
          //                               spreadRadius: 2,
          //                               blurRadius: 5,
          //                               offset: Offset(0, 2),
          //                             ),
          //                           ],
          //                         ),
          //                         child: Center(
          //                           child: Icon(
          //                             Icons.image_outlined,
          //                             size: 20,
          //                             color: Colors.grey[500],
          //                           ),
          //                         ),
          //                       )),
          //           ),
          //         ],
          //       )),
          // if (Categorie != null && Categorie!.label == "Livraison")
          //   Container(
          //       margin: EdgeInsets.symmetric(vertical: 8.0),
          //       padding: EdgeInsets.all(8.0),
          //       decoration: BoxDecoration(
          //         borderRadius: BorderRadius.circular(12.0),
          //         border: Border.all(
          //           color: Colors.grey.withOpacity(0.5),
          //         ),
          //       ),
          //       child: Row(
          //         children: [
          //           Text(translate("Photo du permis de conduire", AllArabic, AllEnglish)),
          //           SizedBox(
          //             width: 20,
          //           ),
          //           GestureDetector(
          //             onTap: () => _getImage(4, true),
          //             child: Container(
          //                 //    width: 100,
          //                 margin: EdgeInsets.all(8.0),
          //                 child: permi != null
          //                     ? ClipRRect(
          //                         borderRadius: BorderRadius.circular(12.0),
          //                         child: permi!.path.endsWith('.pdf') // Check if it's a PDF
          //                             ? Container(
          //                                 width: MediaQuery.of(context).size.width - 250,
          //                                 child: Text(
          //                                   '${permi!.path.split('/').last}',
          //                                   style: TextStyle(
          //                                     fontSize: 12,
          //                                     fontWeight: FontWeight.bold,
          //                                     color: Colors.red,
          //                                   ),
          //                                   maxLines: 1,
          //                                   overflow: TextOverflow.ellipsis,
          //                                 ),
          //                               )
          //                             : Container(
          //                                 height: 100,
          //                                 width: 100,
          //                                 child: Image.file(
          //                                   permi!,
          //                                   fit: BoxFit.cover,
          //                                 )),
          //                       )
          //                     : Container(
          //                         padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          //                         decoration: BoxDecoration(
          //                           color: Colors.grey[200],
          //                           borderRadius: BorderRadius.circular(12.0),
          //                           boxShadow: [
          //                             BoxShadow(
          //                               color: Colors.grey.withOpacity(0.3),
          //                               spreadRadius: 2,
          //                               blurRadius: 5,
          //                               offset: Offset(0, 2),
          //                             ),
          //                           ],
          //                         ),
          //                         child: Center(
          //                           child: Icon(
          //                             Icons.image_outlined,
          //                             size: 20,
          //                             color: Colors.grey[500],
          //                           ),
          //                         ),
          //                       )),
          //           ),
          //         ],
          //       )),
          // SizedBox(
          //   height: size.height * 0.02,
          // ),
          // Row(
          //   children: [
          //     Checkbox(
          //       activeColor: Color(0xFF005187),
          //       value: instantane,
          //       onChanged: (value) {
          //         setState(() {
          //           instantane = value!;
          //         });
          //       },
          //     ),
          //     Text(
          //       translate('Candidature Instantanée', AllArabic, AllEnglish),
          //       style: TextStyle(fontSize: 16),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  _buildPersonalInfoStep() {
    var size = MediaQuery.of(context).size;
    return Form(
      key: _formKey1,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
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
                    if (value == null || value.isEmpty || value.length < 2) {
                      return 'Veuillez entrer votre nom complet';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 10.0,
              ),
              Expanded(
                child: TextFormField(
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
                    if (value == null || value.isEmpty || value.length < 2) {
                      return 'Veuillez entrer votre nom complet';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          SizedBox(
            height: size.height * 0.02,
          ),
          TextFormField(
            style: const TextStyle(fontSize: 16),
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.phone),
              hintText: translate('Téléphone', signup_arabic, signup_english),
              contentPadding: EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
            ),
            keyboardType: TextInputType.phone,
            controller: phoneController,
            validator: (value) {
              if (value == null || value.isEmpty || value.length <= 8) {
                return 'Veuillez entrer votre numéro de téléphone';
              }
              return null;
            },
          ),
          SizedBox(
            height: size.height * 0.02,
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
                  Text(translate("Photo de profil", AllArabic, AllEnglish)),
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
                                borderRadius: BorderRadius.circular(12.0),
                                child: Profilepicture!.path
                                        .endsWith('.pdf') // Check if it's a PDF
                                    ? Container(
                                        width:
                                            MediaQuery.of(context).size.width -
                                                250,
                                        child: Text(
                                          '${Profilepicture!.path.split('/').last}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                  borderRadius: BorderRadius.circular(12.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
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
        ],
      ),
    );
  }

  _buildAuthInfoStep() {
    var size = MediaQuery.of(context).size;
    return Form(
      key: _formKey4,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              if (value == null || value.isEmpty || value.length < 4) {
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
                icon:
                    Icon(obscureText ? Icons.visibility : Icons.visibility_off),
                onPressed: () {
                  setState(() {
                    obscureText = !obscureText;
                  });
                },
              ),
              hintText:
                  translate('Mot de passe', signup_arabic, signup_english),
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
                icon: Icon(
                    obscureText2 ? Icons.visibility : Icons.visibility_off),
                onPressed: () {
                  setState(() {
                    obscureText2 = !obscureText2;
                  });
                },
              ),
              hintText: translate(
                  'Confirmer le mot de passe', signup_arabic, signup_english),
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
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          translate("J'accepte", signup_arabic, signup_english),
                    ),
                    const TextSpan(text: ' '),
                    TextSpan(
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          launchUrl(Uri.parse("https://aircub.ma/terms"));
                        },
                      text: translate('les conditions', AllArabic, AllEnglish),
                      style: TextStyle(
                        decoration: TextDecoration.underline, // add underline
                      ),
                    ),
                  ],
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005187),
                  ),
                ),
              ),
              // Text(
              //   translate("J'accepte les conditions", signup_arabic, signup_english),
              //   style: TextStyle(fontSize: 16),
              // ),
            ],
          ),
        ],
      ),
    );
  }
}
