import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aircub/models/Client/city.dart';
import 'package:aircub/models/new_client/list_services.dart';
import 'package:aircub/models/new_client/painter_steps.dart';
import 'package:aircub/models/new_client/prestataire_map.dart';
import 'package:aircub/transition/drawer_tr.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_place/google_place.dart';

class ForumForm extends StatefulWidget {
  final Service Service1;
  final Service Service2;
  int steps;
  ForumForm(
      {Key? key,
      required this.Service1,
      required this.Service2,
      required this.steps})
      : super(key: key);

  @override
  _ForumFormState createState() => _ForumFormState();
}

class _ForumFormState extends State<ForumForm> {
  List<File?> _images = List.generate(5, (_) => null);

  int activeStep = 0;
  int currentStep = 0;
  int totalSteps = 2;
  LatLng currentMapPosition = LatLng(35.7596, -5.8330);
  late GoogleMapController mapController;

  int selectedHours = 1;
  DateTime selectedDate = DateTime.now();
  String selectedHour = '9:00 AM';
  List<String> availableHours = [
    '9:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '1:00 PM',
    '2:00 PM',
    '3:00 PM',
    '4:00 PM',
    '5:00 PM',
    '6:00 PM',
    '7:00 PM',
    '8:00 PM'
  ];
  TimeOfDay? maintime;
  DateTime selectedDateTime = DateTime.now();
  City? _selectedCity;
  ///////////////////////////////////////////
  String selectedOption = 'manual';
  TextEditingController addressController = TextEditingController();
  TextEditingController zipController = TextEditingController();
  LatLng? selectedMapPosition;
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController objectController = TextEditingController();
  TextEditingController commentController = TextEditingController();

  TextEditingController NomCotroller = TextEditingController();
  TextEditingController PreNomCotroller = TextEditingController();
  TextEditingController EmailController = TextEditingController();
  TextEditingController PasswrodController = TextEditingController();
  FocusNode nomFocusNode = FocusNode();
  FocusNode prenomFocusNode = FocusNode();
  FocusNode emailFocusNode = FocusNode();
  FocusNode phoneNumberFocusNode = FocusNode();
  FocusNode passwordFocusNode = FocusNode();
  GooglePlace? googlePlace;

  @override
  void dispose() {
    // Dispose the FocusNodes to avoid memory leaks
    nomFocusNode.dispose();
    emailFocusNode.dispose();
    phoneNumberFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _getImage(int index) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    setState(() {
      if (pickedFile != null) {
        _images[index] = File(pickedFile.path);
      }
    });
  }

  bool ciiities = true;

  List<City> moroccanCities = [];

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

  String formatTime(int number) {
    return number < 10 ? '0$number' : number.toString();
  }

  final FocusNode _focusNode = FocusNode();

  String currentAddress = '';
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
            addressController.text = addressComponents;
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
      currentMapPosition = location;
    });
    getAddressFromCoordinates(location.latitude, location.longitude);
  }

  Future<void> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled, handle accordingly
      return;
    }

    // Request permission to access location
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle accordingly
      return;
    }

    if (permission == LocationPermission.denied) {
      // Permissions are denied, request permission
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        // Permissions are still not granted, handle accordingly
        return;
      }
    }

    // Permissions are granted, proceed to get the current location
    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      currentMapPosition = LatLng(position.latitude, position.longitude);
    });
    mapController
        .animateCamera(CameraUpdate.newLatLngZoom(currentMapPosition, 13));
    getAddressFromCoordinates(position.latitude, position.longitude);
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
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.delayed(Duration(seconds: 3), () {
      print("good");
      setState(() {
        // Increment the counter after 3 seconds
      });
    });
    _focusNode.addListener(() {
      // Check if the focus node lost focus
      if (!_focusNode.hasFocus) {
        // Unfocus the text field
        _focusNode.unfocus();
      }
    });
    getCities();
    getCurrentLocation();
    _loadLanguage();
  }

  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          icon: const Icon(Icons.arrow_back, color: Color(0xFF005187)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map, color: Colors.transparent),
            onPressed: () {
              /* Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MyHomePage()),
              );*/
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(0.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildStepper(),
              SizedBox(height: 16),
              /* Expanded(
          child: _buildStep(activeStep),
        ),*/
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper() {
    return Stepper(
      elevation: 5,
      type: StepperType.vertical,
      currentStep: activeStep,
      onStepContinue: () {
        setState(() {
          if (activeStep < widget.steps) {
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
        return activeStep != widget.steps
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  TextButton(
                    onPressed: details.onStepCancel,
                    style: TextButton.styleFrom(
                      primary: Color(0xFF005187), // Set text color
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
                          Icon(
                            Icons.arrow_back,
                            color: Color(0xFF005187),
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            translate('Retour', AllArabic, AllEnglish),
                            style: TextStyle(
                                fontSize: 16, color: Color(0xFF005187)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 20,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (activeStep == 0) {
                        details.onStepContinue!();
                      }
                      if (activeStep == 1) {
                        if (addressController.text != '' &&
                            _selectedCity != null) {
                          details.onStepContinue!();
                        }
                      }
                      if (activeStep == 2) {
                        if (objectController.text != '') {
                          details.onStepContinue!();
                        }
                      }
                      if (activeStep == 3 && widget.steps == 4) {
                        details.onStepContinue!();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      elevation: 3, // Set elevationh
                      primary: Color(0xFF005187), // Set button background color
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
                            translate('Suivant', AllArabic, AllEnglish),
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                  /* TextButton(
                onPressed: details.onStepCancel,
                child: const Text('CANCEL'),
              ),*/
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  isLoading
                      ? Center(child: CircularProgressIndicator())
                      : TextButton(
                          onPressed: () {
                            /* Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => MapPage()),
                        );*/
                            create_prestation();
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            elevation: 3, // Set elevationh
                            primary: Color(
                                0xFF005187), // Set button background color
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  10.0), // Set border radius
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  translate('Comfirmer', AllArabic, AllEnglish),
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.white),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ],
                            ),
                          ),
                        ),
                  const SizedBox(
                    width: 20,
                  ),
                  TextButton(
                    onPressed: details.onStepCancel,
                    style: TextButton.styleFrom(
                      primary: Color(0xFF005187), // Set text color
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
                          Icon(
                            Icons.arrow_back,
                            color: Color(0xFF005187),
                            size: 24,
                          ),
                          SizedBox(width: 8),
                          Text(
                            translate('Retour', AllArabic, AllEnglish),
                            style: TextStyle(
                                fontSize: 16, color: Color(0xFF005187)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  /* TextButton(
                onPressed: details.onStepCancel,
                child: const Text('CANCEL'),
              ),*/
                ],
              );
      },
      physics: ClampingScrollPhysics(),
      steps: [
        Step(
            isActive: true,
            title: Row(children: [
              Text(
                translate("Temps", AllArabic, AllEnglish),
                style: TextStyle(fontSize: 16, color: Color(0xFF005187)),
              ),
              SizedBox(
                width: 8,
              ),
              Icon(Icons.access_time, color: Color(0xFF005187)),
            ]),
            content: _buildTimesStep()),
        Step(
            isActive: activeStep > 0,
            title: Row(children: [
              Text(
                translate("Localisation", AllArabic, AllEnglish),
                style: TextStyle(
                    fontSize: 16,
                    color: activeStep > 0 ? Color(0xFF005187) : Colors.grey),
              ),
              SizedBox(
                width: 8,
              ),
              Icon(Icons.maps_home_work,
                  color: activeStep > 0 ? Color(0xFF005187) : Colors.grey),
            ]),
            content: _buildPersonalInfoStep()),
        Step(
            isActive: activeStep > 1,
            title: Row(children: [
              Text(
                translate("Note reservation", AllArabic, AllEnglish),
                style: TextStyle(
                    fontSize: 16,
                    color: activeStep > 1 ? Color(0xFF005187) : Colors.grey),
              ),
              SizedBox(
                width: 8,
              ),
              Icon(Icons.description,
                  color: activeStep > 1 ? Color(0xFF005187) : Colors.grey),
            ]),
            content: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStepContainer(
                    Icons.assignment,
                    translate('Titre', AllArabic, AllEnglish),
                    objectController,
                    1),
                _buildStepContainer(
                    Icons.comment,
                    translate('Description', AllArabic, AllEnglish),
                    commentController,
                    2),
              ],
            )),
        Step(
          isActive: activeStep > 2,
          title: Row(children: [
            Text(
              translate("Ajouter des photos", AllArabic, AllEnglish),
              style: TextStyle(
                  fontSize: 16,
                  color: activeStep > 2 ? Color(0xFF005187) : Colors.grey),
            ),
            SizedBox(
              width: 8,
            ),
            Icon(Icons.camera_alt,
                color: activeStep > 2 ? Color(0xFF005187) : Colors.grey),
          ]),
          content: Container(
            height: 120,
            // margin: EdgeInsets.only(left: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _getImage(index),
                  child: Container(
                    width: 100,
                    margin: EdgeInsets.all(8.0),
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
                    child: _images[index] != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.file(
                              _images[index]!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 40,
                              color: Colors.grey[500],
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.steps == 4)
          Step(
              isActive: activeStep > 3,
              title: Row(children: [
                Text(
                  translate("Contact", AllArabic, AllEnglish),
                  style: TextStyle(
                      fontSize: 16,
                      color: activeStep > 3 ? Color(0xFF005187) : Colors.grey),
                ),
                SizedBox(
                  width: 8,
                ),
                Icon(Icons.mail,
                    color: activeStep > 3 ? Color(0xFF005187) : Colors.grey),
              ]),
              content: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStepContainer2(
                    Icons.person,
                    translate('Nom', AllArabic, AllEnglish),
                    NomCotroller,
                    nomFocusNode,
                    1,
                  ),
                  _buildStepContainer2(
                    Icons.person,
                    translate('Prenon', AllArabic, AllEnglish),
                    PreNomCotroller,
                    prenomFocusNode,
                    1,
                  ),
                  _buildStepContainer2(
                    Icons.email,
                    translate('Email', AllArabic, AllEnglish),
                    EmailController,
                    emailFocusNode,
                    2,
                  ),
                  _buildStepContainer2(
                    Icons.phone,
                    translate('Numéro de téléphone', AllArabic, AllEnglish),
                    phoneNumberController,
                    phoneNumberFocusNode,
                    0,
                  ),
                  _buildStepContainer2(
                    Icons.lock,
                    translate('Mot de passe', AllArabic, AllEnglish),
                    PasswrodController,
                    passwordFocusNode,
                    2,
                  ),
                ],
              )),
      ],
    );
  }

  Widget _buildStepContainer(IconData iconData, String labelText,
      TextEditingController controller, int stepIndex) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: TextField(
            minLines:
                labelText == translate('Description', AllArabic, AllEnglish)
                    ? 3
                    : 1,
            maxLines:
                labelText == translate('Description', AllArabic, AllEnglish)
                    ? 3
                    : 1,
            controller: controller,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: '$labelText',
              hintStyle: TextStyle(
                color: Colors.grey,
              ),
              prefixIcon: Icon(iconData, color: Colors.grey[600]),
            ),
            style: TextStyle(
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContainer2(
    IconData iconData,
    String labelText,
    TextEditingController controller,
    FocusNode focusNode,
    int stepIndex,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: focusNode.hasFocus ? Color(0xFF005187) : Colors.grey,
          ),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: TextField(
            keyboardType: iconData == Icons.phone ? TextInputType.number : null,
            focusNode: focusNode,
            controller: controller,
            onSubmitted: (_) {
              // Callback when the "Done" or "Enter" button is pressed
              _focusNode.unfocus(); // Close the keyboard
            },
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: '$labelText',
              hintStyle: TextStyle(
                color: Colors.grey,
              ),
              prefixIcon: Icon(
                iconData,
                color:
                    focusNode.hasFocus ? Color(0xFF005187) : Colors.grey[600],
              ),
            ),
            style: TextStyle(
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDottedLine(Color lineColor) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.2,
      height: 2,
      child: CustomPaint(
        painter: CostumDottedLinePainter(color: lineColor),
      ),
    );
  }

  Widget _buildStep(int stepIndex) {
    switch (stepIndex) {
      case 0:
        return _buildTimesStep();
      case 1:
        return _buildPersonalInfoStep();
      case 2:
        return _buildCommentsAndImagesStep();
      default:
        return Container();
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      locale: Locale(
        'en', // Set your desired locale
      ),
    );
    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  Widget _buildTimesStep() {
    return Form(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _number = 2;
                  });
                },
                style: ButtonStyle(
                  elevation: MaterialStateProperty.all<double>(5.0),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                  backgroundColor: _number == 2
                      ? MaterialStateProperty.all(
                          Theme.of(context).primaryColor)
                      : MaterialStateProperty.all(Colors.white),
                ),
                child: Text(
                  '2 h',
                  style: TextStyle(
                    color: _number == 2
                        ? Colors.white
                        : Theme.of(context).primaryColor,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _number = 4;
                  });
                },
                style: ButtonStyle(
                  elevation: MaterialStateProperty.all<double>(5.0),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                  backgroundColor: _number == 4
                      ? MaterialStateProperty.all(
                          Theme.of(context).primaryColor)
                      : MaterialStateProperty.all(Colors.white),
                ),
                child: Text(
                  '4 h',
                  style: TextStyle(
                    color: _number == 4
                        ? Colors.white
                        : Theme.of(context).primaryColor,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _number = 6;
                  });
                },
                style: ButtonStyle(
                  elevation: MaterialStateProperty.all<double>(5.0),
                  shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                  backgroundColor: _number == 6
                      ? MaterialStateProperty.all(
                          Theme.of(context).primaryColor)
                      : MaterialStateProperty.all(Colors.white),
                ),
                child: Text(
                  '6 h',
                  style: TextStyle(
                    color: _number == 6
                        ? Colors.white
                        : Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            width: MediaQuery.of(context).size.width * 0.8,
            height: 50,
            padding: EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: Offset(0, 2), // changes position of shadow
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  Icon(Icons.timer, color: Color(0xFF005187)),
                  SizedBox(
                    width: 8,
                  ),
                  Text(
                    translate("Heure travaill", AllArabic, AllEnglish) + " : ",
                    style: TextStyle(fontSize: 16),
                  )
                ]),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF005187),
                        ),
                        child: GestureDetector(
                          child: Icon(Icons.remove, color: Colors.white),
                          onTap: _decrementNumber,
                        ),
                      ),
                      SizedBox(
                        width: 8,
                      ),
                      Text(
                        '$_number h',
                        style: TextStyle(fontSize: 16.0),
                      ),
                      SizedBox(
                        width: 8,
                      ),
                      Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF005187),
                        ),
                        child: GestureDetector(
                          child: Icon(Icons.add, color: Colors.white),
                          onTap: _incrementNumber,
                        ),
                      ),
                    ])
              ],
            ),
          ),
          SizedBox(height: 16),
          GestureDetector(
            child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: 50,
                padding: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 2), // changes position of shadow
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Icon(Icons.calendar_month, color: Color(0xFF005187)),
                      SizedBox(
                        width: 8,
                      ),
                      Text(
                        translate("Date choisi", AllArabic, AllEnglish) + " : ",
                        style: TextStyle(fontSize: 16),
                      )
                    ]),
                    Row(
                        //  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Center(
                            child: Text(
                              "${selectedDate.toString().substring(0, 10) == DateTime.now().toString().substring(0, 10) ? translate("Aujourd'hui", AllArabic, AllEnglish) : selectedDate.toLocal()}"
                                  .split(' ')[0],
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          if (selectedDate.toString().substring(0, 10) !=
                              DateTime.now().toString().substring(0, 10))
                            GestureDetector(
                                child: Icon(Icons.autorenew,
                                    color: Color(0xFF005187)),
                                onTap: () {
                                  setState(() {
                                    selectedDate = DateTime.now();
                                  });
                                }),
                        ])
                  ],
                )),
            onTap: () async {
              DateTime? pickedDate = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime(2101),
                locale: selectedLanguage == "English"
                    ? Locale('en', '')
                    : selectedLanguage == "Arabic"
                        ? Locale('ar', '')
                        : Locale("fr", 'FR'),
                builder: (BuildContext context, Widget? child) {
                  return Theme(
                    data: ThemeData(
                      primarySwatch: createMaterialColor(
                          Color(0xFF005187)), // Custom orange color
                      colorScheme: ColorScheme.light(
                          primary: Color(0xFF005187)), // Custom orange color
                      buttonTheme:
                          ButtonThemeData(textTheme: ButtonTextTheme.primary),
                    ),
                    child: child!,
                  );
                },
              );
              if (pickedDate != null && pickedDate != selectedDate)
                setState(() {
                  selectedDate = pickedDate;
                });
            },
          ),
          SizedBox(height: 16),
          GestureDetector(
            child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: 50,
                padding: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 2), // changes position of shadow
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Icon(Icons.access_alarm, color: Color(0xFF005187)),
                      SizedBox(
                        width: 8,
                      ),
                      Text(
                        translate("Heure choisi", AllArabic, AllEnglish) +
                            " : ",
                        style: TextStyle(fontSize: 16),
                      )
                    ]),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Center(
                            child: Text(
                              maintime == null
                                  ? translate(
                                      'Maintenant', AllArabic, AllEnglish)
                                  : formatTime(maintime!.hour) +
                                      ':' +
                                      formatTime(maintime!.minute),
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          if (maintime != null)
                            GestureDetector(
                                child: Icon(Icons.autorenew,
                                    color: Color(0xFF005187)),
                                onTap: () {
                                  setState(() {
                                    maintime = null;
                                  });
                                }),
                        ])
                  ],
                )),
            onTap: () async {
              TimeOfDay? pickedTime = await showTimePicker(
                initialEntryMode: TimePickerEntryMode.input,
                context: context,
                initialTime: maintime ?? TimeOfDay.now(),
                builder: (BuildContext context, Widget? child) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                        alwaysUse24HourFormat:
                            true), // Set alwaysUse24HourFormat to true
                    child: Theme(
                      data: ThemeData(
                        primarySwatch: createMaterialColor(
                            Color(0xFF005187)), // Custom orange color
                        colorScheme: ColorScheme.light(
                            primary: Color(0xFF005187)), // Custom orange color
                        buttonTheme:
                            ButtonThemeData(textTheme: ButtonTextTheme.primary),
                      ),
                      child: child!,
                    ),
                  );
                },
              );

              setState(() {
                maintime = pickedTime;
              });
            },
          ),
          SizedBox(height: 32),
          /*   ElevatedButton(
            onPressed: () {
              setState(() {
                activeStep++;
              });
            },
            style: ElevatedButton.styleFrom(
              elevation: 3, // Set elevation
              primary: Color(0xFF005187), // Set button background color
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0), // Set border radius
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 24,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Suivant',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ],
              ),
            ),
          )*/
        ],
      ),
    );
  }

  Widget _buildPersonalInfoStep() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.8,
      height: 350,
      child: ListView(
        children: [
          /*  Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              buildOptionButton(translate('Manual', AllArabic, AllEnglish),
                  selectedOption == 'manual'),
              buildOptionButton(translate('Map', AllArabic, AllEnglish),
                  selectedOption == 'map'),
              // buildOptionButton('Current', selectedOption == 'current'),
            ],
          ),
          SizedBox(height: 20),*/
          // buildManualSelection(),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: DropdownButton<City>(
                  isExpanded: true,
                  dropdownColor: Colors.grey[200],
                  hint: Row(
                    // Sélectionner une ville
                    children: [
                      Text(translate(
                          'Sélectionner une ville', AllArabic, AllEnglish)),
                    ],
                  ),
                  value: _selectedCity,
                  onChanged: (City? newValue) {
                    setState(() {
                      _selectedCity = newValue!;
                    });
                  },
                  items:
                      moroccanCities.map<DropdownMenuItem<City>>((City city) {
                    return DropdownMenuItem<City>(
                      value: city,
                      child: Text(selectedLanguage == "English"
                          ? city.nameEN
                          : selectedLanguage == "Arabic"
                              ? city.nameAR
                              : city.name),
                    );
                  }).toList(),
                  underline: Container(),
                  icon: Icon(Icons.arrow_drop_down),
                  iconSize: 32,
                ),
              ),
            ),
          ),
          GooglePlaceAutoCompleteTextField(
            textEditingController: addressController,
            googleAPIKey: "AIzaSyBseovizh11oZsdY9d3CLNaqKSap-V9Zdc",
            inputDecoration: InputDecoration(),
            debounceTime: 800,
            countries: ["ma"],
            isLatLngRequired: true,
            getPlaceDetailWithLatLng: (Prediction prediction) {
              print("placeDetails" + prediction.lng.toString());
              setState(() {
                try {
                  currentMapPosition = LatLng(
                    double.parse(prediction.lat!),
                    double.parse(prediction.lng!),
                  );
                  mapController.animateCamera(
                    CameraUpdate.newLatLngZoom(
                      LatLng(
                        double.parse(prediction.lat!),
                        double.parse(prediction.lng!),
                      ),
                      13,
                    ),
                  );
                  print(
                      "Latitude: ${currentMapPosition.latitude}, Longitude: ${currentMapPosition.longitude}");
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
              addressController.text = prediction.description ?? '';
              addressController.selection = TextSelection.fromPosition(
                  TextPosition(offset: prediction.description!.length));

              if (prediction.lat != null) {
                double latitude = double.parse(prediction.lat!);
                double longitude = double.parse(prediction.lng!);
                // Move the camera to the selected location
                mapController.animateCamera(
                  CameraUpdate.newLatLngZoom(
                    LatLng(latitude, longitude),
                    13,
                  ),
                );
              }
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
            controller: addressController,
            maxLines: 3,
            minLines: 1,
            onChanged: (value) {
              // Fetch suggestions from the Places API as the user types
              fetchSuggestions(value);
            },
            decoration: InputDecoration(
              hintText:
              contentPadding:
                  EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),*/
          SizedBox(
            height: 20,
          ),
          buildMapSelection(),
          /* if (selectedOption == 'current')
            buildMapSelection(), */
        ],
      ),
    );
  }

  Widget buildOptionButton(String option, bool isSelected) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          selectedOption = option.toLowerCase();
        });
      },
      style: ButtonStyle(
          backgroundColor: isSelected
              ? MaterialStateProperty.all(Color(0xFF005187))
              : MaterialStateProperty.all(Colors.grey[300]),
          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(10.0), // Adjust the radius as needed
            ),
          )),
      child: Text(
        option,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  Widget buildManualSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: DropdownButton<City>(
                isExpanded: true,
                dropdownColor: Colors.grey[200],
                hint: Row(
                  // Sélectionner une ville
                  children: [
                    Text(translate(
                        'Sélectionner une ville', AllArabic, AllEnglish)),
                  ],
                ),
                value: _selectedCity,
                onChanged: (City? newValue) {
                  setState(() {
                    _selectedCity = newValue!;
                  });
                },
                items: moroccanCities.map<DropdownMenuItem<City>>((City city) {
                  return DropdownMenuItem<City>(
                    value: city,
                    child: Text(city.name),
                  );
                }).toList(),
                underline: Container(),
                icon: Icon(Icons.arrow_drop_down),
                iconSize: 32,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius:
                  BorderRadius.circular(10.0), // Optional: Add rounded corners
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextField(
                controller: addressController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: translate('Address', AllArabic, AllEnglish),
                  prefixIcon: Icon(Icons.location_city,
                      color: Colors.grey[600]), // Adjust icon color
                ),
              ),
            ),
          ),
        ),
        /* Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius:
                  BorderRadius.circular(10.0), // Optional: Add rounded corners
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextField(
                controller: zipController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'zip code',
                  prefixIcon: Icon(Icons.location_on,
                      color: Colors.grey[600]), // Adjust icon color
                ),
              ),
            ),
          ),
        ),*/
        SizedBox(height: 10),
      ],
    );
  }

  Widget buildMapSelection() {
    return Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(15), // Adjust the radius as needed
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5.0)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15), // Same radius as decoration
          child: GoogleMap(
            onMapCreated: (controller) {
              mapController = controller;
            },
            onTap: _onMapTap,
            initialCameraPosition: CameraPosition(
              target: currentMapPosition,
              zoom: 13,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            markers: {
              Marker(
                markerId: MarkerId('current_position'),
                position: currentMapPosition,
                onDragEnd: (newPosition) {
                  setState(() {
                    currentMapPosition = newPosition;
                  });
                },
                infoWindow: InfoWindow(
                  title: 'Current Location',
                  snippet: currentAddress,
                ),
              ),
            },
          ),
        ));
  }

  Widget buildCurrentLocation() {
    return Center(
      child: Text('Current Location: [Current Latitude, Current Longitude]'),
    );
  }

  Widget _buildCommentsAndImagesStep() {
    return Form(
      child: ListView(
        children: [
          // ... (your form fields related to Comments and Images)
        ],
      ),
    );
  }

  int _number = 1;

  void _incrementNumber() {
    setState(() {
      _number++;
    });
  }

  void _decrementNumber() {
    if (_number > 1) {
      setState(() {
        _number--;
      });
    }
  }

  MaterialColor createMaterialColor(Color color) {
    List<int> strengths = <int>[
      50,
      100,
      200,
      300,
      400,
      500,
      600,
      700,
      800,
      900
    ];
    Map<int, Color> swatch = <int, Color>{};
    final int r = color.red, g = color.green, b = color.blue;

    for (int strength in strengths) {
      final double weight = 1.0 - (strength / 900);
      swatch[strength] = Color.fromRGBO(
        r,
        g,
        b,
        weight,
      );
    }

    return MaterialColor(color.value, swatch);
  }

  Future<void> create_prestation() async {
    bool resu = true;
    setState(() {
      isLoading = true;
    });
    if (widget.steps == 4) {
      resu = await createAccount();
    }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? authToken = "Bearer " + prefs.getString('authToken').toString();
    String? phone = prefs.getString('phone');
    if (widget.steps == 4) {
      phone = phoneNumberController.text;
    }
    String? localId = prefs.getString('id');
    String apiUrl = 'https://app.aircub.ma/api/client/Prestations';
    String? base64Image1 = null;
    String? base64Image2 = null;
    String? base64Image3 = null;
    if (_images[0] != null) {
      Uint8List imageBytes = _images[0]!.readAsBytesSync();
      base64Image1 = base64Encode(imageBytes);
    }
    if (_images[1] != null) {
      Uint8List imageBytes = _images[1]!.readAsBytesSync();
      base64Image2 = base64Encode(imageBytes);
    }
    if (_images[2] != null) {
      Uint8List imageBytes = _images[2]!.readAsBytesSync();
      base64Image3 = base64Encode(imageBytes);
    }

    Map<String, dynamic> requestBody = {
      'client_id': localId,
      'categorys_id': widget.Service1.id,
      'metier_id': widget.Service2.id,
      'date': selectedDate.toLocal().toString().substring(0, 10),
      'time': maintime != null
          ? (formatTime(maintime!.hour) + ':' + formatTime(maintime!.minute))
          : DateTime.now().toString().substring(0, 16),
      'ville_id': _selectedCity!.id,
      'nbr_heurs': _number,
      'adresse': addressController.text,
      'tel': phone,
      'titre': objectController.text,
      'description': commentController.text,
      // 'payment_method': 0,
      'specialite_id': widget.Service1.id,
      'image1': base64Image1,
      'image2': base64Image2,
      'image3': base64Image3,
    };

    if (resu) {
      try {
        final response = await http.post(
          Uri.parse(apiUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': authToken
          },
          body: jsonEncode(requestBody),
        );
        jsonDecode(response.body).forEach((key, value) {
          print('$key: $value');
        });

        if (response.statusCode == 200 || response.statusCode == 201) {
          Map<String, dynamic> apiResponse =
              jsonDecode(response.body)['prestation'];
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
          // print(apiResponse['id']);
          Navigator.pop(context);
          Navigator.pop(context);
          Navigator.pop(context);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => MapPage(
                apiResponse['id'].toString(),
              ),
            ),
          );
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
      } catch (error) {
        print('Error: $error');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: const Text("Échec de la réservation"),
          onDismiss: () {},
        ).show(context);
      }
    } else {}
    setState(() {
      isLoading = false;
    });
  }

  Future<bool> createAccount() async {
    print('i m executed');
    String apiUrl = "https://app.aircub.ma/api/register";

    Map<String, String> body;

    body = {
      "email": EmailController.text,
      "password": PasswrodController.text,
      "firstname": NomCotroller.text,
      "lastname": PreNomCotroller.text,
      "tel": phoneNumberController.text,
    };
    body.forEach((key, value) {
      print('$key: $value');
    });
    if (NomCotroller.text.length > 4 &&
        PreNomCotroller.text.length > 4 &&
        phoneNumberController.text.length > 4 &&
        PasswrodController.text.length > 4) {
      try {
        final response = await http.post(
          Uri.parse(apiUrl),
          body: body,
        );
        print(response.body);

        if (response.statusCode == 201 ||
            response.statusCode == 200 ||
            response.statusCode == 200 ||
            response.statusCode == 201) {
          Map<String, dynamic> data = json.decode(response.body);

          String tokenFromResponse = data['token'];

          data = data['user'];

          SharedPreferences prefs = await SharedPreferences.getInstance();
          print('Before saving to SharedPreferences:');
          print('authToken: $tokenFromResponse');

          print('id: ${data['id']}');
          print('password: ${PasswrodController.text}');
          prefs.setString('authToken', tokenFromResponse);
          prefs.setString('firstname', NomCotroller.text);
          prefs.setString('lastname', PreNomCotroller.text);
          prefs.setString('email', EmailController.text);
          prefs.setString('phone', phoneNumberController.text);
          prefs.setString('id', data['id'].toString());
          prefs.setString('password', PasswrodController.text);
          return true;
        } else {
          ElegantNotification.error(
            animationDuration: const Duration(milliseconds: 600),
            width: 360,
            notificationPosition: NotificationPosition.bottomCenter,
            animation: AnimationType.fromBottom,
            title: const Text('Error'),
            description: const Text(
                'Échec de la connexion, identifiant ou mot de passe incorrect'),
            onDismiss: () {},
          ).show(context);
          return false;
        }
      } catch (e) {
        print('Error during HTTP request: $e');
        ElegantNotification.error(
          animationDuration: const Duration(milliseconds: 600),
          width: 360,
          notificationPosition: NotificationPosition.bottomCenter,
          animation: AnimationType.fromBottom,
          title: const Text('Error'),
          description: Text("Error during HTTP request: $e"),
          onDismiss: () {},
        ).show(context);
        return false;
      }
    } else {
      ElegantNotification.error(
        animationDuration: const Duration(milliseconds: 600),
        width: 360,
        notificationPosition: NotificationPosition.bottomCenter,
        animation: AnimationType.fromBottom,
        title: const Text('Error'),
        description: Text("Remplir tout les champs"),
        onDismiss: () {},
      ).show(context);
      return false;
    }
  }
}

class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.grey
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;

    double dashWidth = 5;
    double dashSpace = 5;

    double startY = size.height / 2;
    double endX = size.width;

    double currentX = 0;

    while (currentX < endX) {
      canvas.drawLine(Offset(currentX, startY),
          Offset(currentX + dashWidth, startY), paint);
      currentX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
